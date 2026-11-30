// Hongo: micelio que crece y se extiende sobre la imagen, con venas que se ramifican.
// Inspirado en las intros de series donde el hongo invade la pantalla (The Last of Us).
// Para OBS Studio (plugin obs-shaderfilter): Filtros → + → User-defined shader → Load shader text
// from file. Va encima de la fuente; en una fuente de color negra se ve solo el hongo.
//
// Como funciona (sin estado, todo se calcula cada cuadro):
//   - Cada pixel tiene un "tiempo de llegada": su distancia al origen (centro, puntos, bordes o
//     abajo), deformada con ruido para que el frente avance irregular.
//   - Las venas son curvas de nivel de ruido fractal deformado, de ancho constante en pixeles;
//     las gruesas llegan primero y se adelantan al frente, las finas rellenan detras.
//   - El ancho de cada vena crece con la edad, asi las puntas se afilan donde todavia avanza.

uniform bool auto_play<
    string label = "Reproducir en bucle (ignora Progreso)";
> = true;

uniform float duration<
    string label = "Duracion (s)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 60.0; float step = 0.5;
> = 10.0;

uniform float progress<
    string label = "Progreso (%)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 0.1;
> = 60.0;

uniform bool wither<
    string label = "Retirarse al final del bucle";
> = true;

uniform int origin<
    string label = "Origen";
    string widget_type = "select";
    int    option_0_value = 0; string option_0_label = "Punto (Posicion X/Y)";
    int    option_1_value = 1; string option_1_label = "Puntos al azar";
    int    option_2_value = 2; string option_2_label = "Desde los bordes";
    int    option_3_value = 3; string option_3_label = "Desde abajo";
> = 0;

uniform float center_x<
    string label = "Posicion X (0 = centro; con Punto)";
    string widget_type = "slider";
    float minimum = -0.5; float maximum = 0.5; float step = 0.005;
> = 0.0;

uniform float center_y<
    string label = "Posicion Y (0 = centro; con Punto)";
    string widget_type = "slider";
    float minimum = -0.5; float maximum = 0.5; float step = 0.005;
> = 0.0;

uniform int seed_count<
    string label = "Cantidad de puntos (con Puntos al azar)";
    string widget_type = "slider";
    int minimum = 1; int maximum = 8; int step = 1;
> = 3;

uniform float vein_scale<
    string label = "Tamano de las venas (% del alto)";
    string widget_type = "slider";
    float minimum = 1.0; float maximum = 12.0; float step = 0.1;
> = 4.0;

uniform float detail<
    string label = "Ramas finas";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.8;

uniform bool behind<
    string label = "Detras de la imagen (la fuente queda encima, como un logo)";
> = false;

uniform float density<
    string label = "Relleno entre venas";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.85;

uniform float4 base_color<
    string label = "Color del cuerpo";
> = {0.09, 0.06, 0.035, 1.0};

uniform float4 vein_color<
    string label = "Color de las venas";
> = {0.78, 0.56, 0.30, 1.0};

uniform float4 tip_color<
    string label = "Color de las puntas";
> = {1.0, 0.86, 0.62, 1.0};

uniform float glow<
    string label = "Brillo de las puntas";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 3.0; float step = 0.05;
> = 1.0;

uniform float stain<
    string label = "Mancha delante del frente";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 0.4;

uniform float fungus_opacity<
    string label = "Opacidad";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 1.0; float step = 0.01;
> = 1.0;

uniform float motion<
    string label = "Movimiento (0 = quieto; respira y se desliza)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 3.0; float step = 0.05;
> = 1.0;

uniform float seed<
    string label = "Variacion (semilla)";
    string widget_type = "slider";
    float minimum = 0.0; float maximum = 100.0; float step = 1.0;
> = 7.0;

// ---- Ruido ------------------------------------------------------------------------------------

float hash21(float2 p)
{
    float3 p3 = frac(float3(p.x, p.y, p.x) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.x + p3.y) * p3.z);
}

float vnoise(float2 p)
{
    float2 i = floor(p);
    float2 f = p - i;
    float2 u = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + float2(1.0, 0.0));
    float c = hash21(i + float2(0.0, 1.0));
    float d = hash21(i + float2(1.0, 1.0));
    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
}

float fbm(float2 p)
{
    float s = 0.5 * vnoise(p);
    s += 0.25 * vnoise(p * 2.03 + float2(17.0, 5.0));
    s += 0.125 * vnoise(p * 4.01 + float2(41.0, 23.0));
    s += 0.0625 * vnoise(p * 8.05 + float2(7.0, 61.0));
    return s / 0.9375;
}

// Ruido de valor periodico en x con periodo per (entero; 0 = sin periodo)
float wrapP(float i, float per)
{
    return per > 0.5 ? i - per * floor(i / max(per, 1.0)) : i;
}

float vnoiseP(float2 p, float per)
{
    float2 i = floor(p);
    float2 f = p - i;
    float2 u = f * f * (3.0 - 2.0 * f);
    float x0 = wrapP(i.x, per);
    float x1 = wrapP(i.x + 1.0, per);
    float a = hash21(float2(x0, i.y));
    float b = hash21(float2(x1, i.y));
    float c = hash21(float2(x0, i.y + 1.0));
    float d = hash21(float2(x1, i.y + 1.0));
    return lerp(lerp(a, b, u.x), lerp(c, d, u.x), u.y);
}

float fbmP(float2 p, float per)
{
    float s = 0.5 * vnoiseP(p, per);
    s += 0.25 * vnoiseP(p * 2.0 + float2(0.0, 17.0), per * 2.0);
    s += 0.125 * vnoiseP(p * 4.0 + float2(0.0, 41.0), per * 4.0);
    return s / 0.875;
}

// ---- Llegada del frente ----------------------------------------------------------------------

// Centro del punto i (en px), dentro del 12–88 % de la pantalla
float2 seedPoint(float i, float sd, float2 S)
{
    return (0.12 + 0.76 * float2(hash21(float2(i * 3.7, sd)), hash21(float2(sd, i * 5.3 + 9.0)))) * S;
}

// Punto elegido con Posicion X/Y (en px)
float2 pointPos(float2 S)
{
    return (float2(center_x, center_y) + 0.5) * S;
}

// Distancia en px al origen elegido
float originDist(float2 p, float2 S, float sd)
{
    if (origin == 0)
        return length(p - pointPos(S));
    if (origin == 2)
        return min(min(p.x, S.x - p.x), min(p.y, S.y - p.y));
    if (origin == 3)
        return S.y - p.y;
    float d = 1e9;
    for (int i = 0; i < 8; i++) {
        if (i < seed_count)
            d = min(d, length(p - seedPoint(float(i), sd, S)));
    }
    return d;
}

// Distancia mas larga que debe recorrer el frente (esquinas, mitades de lado y centro; desde un
// punto la mas lejana siempre es una esquina)
float originReach(float2 S, float sd)
{
    if (origin == 2)
        return 0.5 * min(S.x, S.y);
    if (origin == 3)
        return S.y;
    float r = 0.0;
    for (int k = 0; k < 9; k++) {
        float2 q = float2(fmod(float(k), 3.0), floor(float(k) / 3.0)) * 0.5 * S;
        r = max(r, originDist(q, S, sd));
    }
    return r * 1.1;
}

// Espacio de las venas, en celdas: .x a lo ancho, .y hacia afuera (estirado x4: las hebras van
// hacia afuera). Alrededor de un punto .x da la vuelta con periodo per.
float2 polarSpace(float2 p, float2 c, float id, float2 S, float cell, out float per)
{
    float2 v = p - c;
    float r = length(v);
    float ang = atan2(v.y, v.x) / 6.2831853 + 0.5;
    float R0 = 0.15 * S.y;
    per = max(floor(6.2831853 * R0 / cell), 3.0);
    return float2(ang * per, log(1.0 + r / cell) * (1.0 + R0 / cell) * 0.25 + id * 37.0);
}

// Igual desde los bordes o desde abajo (sin periodo)
float2 edgeSpace(float2 p, float2 S, float cell)
{
    if (origin == 3)
        return float2(p.x / cell, (S.y - p.y) / cell * 0.25);
    float dx = min(p.x, S.x - p.x);
    float dy = min(p.y, S.y - p.y);
    if (dx < dy)
        return float2(p.y / cell + 101.0 * step(S.x * 0.5, p.x), dx / cell * 0.25);
    return float2(p.x / cell + 211.0 * step(S.y * 0.5, p.y), dy / cell * 0.25);
}

// Hebras en el espacio uw: 4 octavas, cada una mas fina, mas tardia y mas lejos del centro (rc,
// en px), asi parecen ramificarse. Devuelve (linea, nucleo de la linea, brillo de la punta).
// seam = 1 donde el cuadro de 2x2 pixeles cruza de un punto a otro: ahi ddx no sirve.
float3 veinLines(float2 uw, float per, float age, float A, float t, float sd, float rc, float cell,
                 float seam)
{
    float lines = 0.0;
    float core = 0.0;
    float tipGlow = 0.0;
    float width = cell * 0.12;
    float delay = -0.06;
    float fq = 1.0;
    for (int k = 0; k < 4; k++) {
        float fk = float(k);
        float on = k == 0 ? 1.0 : saturate(detail * 3.0 - fk + 1.0);
        on *= saturate(rc / (cell * (0.5 + fk * 1.5)));
        float2 q = float2(uw.x * fq, uw.y * fq + fk * 19.7 + sd);
        q.x += (vnoise(float2(q.y * 0.5, fk * 5.0 + sd)) - 0.5) * 1.5;   // serpentea a lo ancho
        float n = fbmP(q, per * fq) - 0.5;
        float g = lerp(abs(ddx(n)) + abs(ddy(n)), 0.6 * fq / cell, seam);
        float dpx = abs(n) / max(g, 1e-5);                     // px hasta la linea
        float ak = age - delay;
        float grow = saturate(ak / 0.12);                       // la punta se afila
        float breathe = 1.0 + 0.12 * motion * sin(t * 1.7 - A * 25.0 + fk);
        float hwid = max(width * grow * breathe, 0.0);
        float l = (1.0 - smoothstep(hwid - 0.5, hwid + 0.75, dpx)) * step(0.0, ak) * on;
        float prof = saturate(1.0 - dpx / max(hwid, 0.5));
        lines = max(lines, l);
        core = max(core, l * prof);
        tipGlow = max(tipGlow, l * exp(-ak / 0.04) * (k == 0 ? 1.0 : 0.6));
        fq *= 2.0;
        width = max(width * 0.6, 0.8);
        delay += 0.07;
    }
    return float3(lines, core, tipGlow);
}

// ---- Hongo ----------------------------------------------------------------------------------

// Devuelve rgb del hongo y en .a su opacidad; stainOut = cuanto oscurecer lo de abajo delante del
// frente. P = avance (0 nada, 1 todo cubierto).
float4 fungus(float2 p, float2 S, float P, float t, float sd, float dens, out float stainOut)
{
    float cell = max(vein_scale * 0.01 * S.y, 6.0);
    float drift = t * motion * 0.02;

    // Deformacion de baja frecuencia: el frente y las venas serpentean
    float2 wq = p / (cell * 7.0) + float2(sd * 1.31, sd * 0.77);
    float2 warp = float2(fbm(wq + drift), fbm(wq + float2(5.2, 1.3) - drift)) - 0.5;
    float2 pw = p + warp * cell * 2.5;

    float A = originDist(pw, S, sd) / max(originReach(S, sd), 1.0);
    A += 0.12 * (fbm(p / (cell * 3.0) + sd) - 0.5);

    // Avance efectivo: con P = 1 hasta las venas finas y el relleno de lo mas lejano ya llegaron
    float G = P * 1.6 - 0.08;
    float age = G - A;
    stainOut = stain * smoothstep(-0.3, 0.0, age) * step(0.001, P);

    // Venas. Con varios puntos cada colonia dibuja sus hebras en su zona y un poco mas alla,
    // asi en el limite se cruzan en vez de cortarse en linea recta.
    float3 L;
    if (origin >= 2) {
        L = veinLines(edgeSpace(pw, S, cell), 0.0, age, A, t, sd, 1e6, cell, 0.0);
    } else {
        float2 c1 = pointPos(S);
        float2 c2 = c1;
        float id1 = 0.0;
        float id2 = 0.0;
        float d1 = length(pw - c1);
        float d2 = 1e9;
        if (origin == 1) {
            d1 = 1e9;
            for (int i = 0; i < 8; i++) {
                if (i < seed_count) {
                    float2 s = seedPoint(float(i), sd, S);
                    float di = length(pw - s);
                    if (di < d1) {
                        d2 = d1; c2 = c1; id2 = id1;
                        d1 = di; c1 = s; id1 = float(i);
                    } else if (di < d2) {
                        d2 = di; c2 = s; id2 = float(i);
                    }
                }
            }
        }
        float seam = step(0.001, abs(ddx(id1)) + abs(ddy(id1)));
        float per;
        L = veinLines(polarSpace(pw, c1, id1, S, cell, per), per, age, A, t, sd, d1, cell, seam);
        float mix2 = smoothstep(cell * 3.0, 0.0, d2 - d1);
        float per2;
        float3 L2 = veinLines(polarSpace(pw, c2, id2, S, cell, per2), per2, age, A, t, sd, d2, cell, seam);
        L = max(L, L2 * mix2);
    }
    float lines = L.x;
    float core = L.y;
    float tipGlow = L.z;

    // Cuerpo: masa con textura que se cierra detras de las venas
    float body = smoothstep(0.0, 0.35, age - 0.2);
    float tex = fbm(p / (cell * 1.2) + sd * 3.0 + drift * 2.0);
    float grain = hash21(floor(p));
    body *= dens * (0.55 + 0.45 * smoothstep(0.25, 0.7, tex));
    body = max(body, smoothstep(0.96, 1.0, P));                 // con P = 1 cubre todo

    float3 c = base_color.rgb * (0.7 + 0.6 * tex) * (0.92 + 0.16 * grain);
    float3 vc = vein_color.rgb * (0.65 + 0.55 * core) * (0.8 + 0.4 * tex);
    c = lerp(c, vc, lines);
    c += tip_color.rgb * tipGlow * glow;
    return float4(c, saturate(max(body, lines)));
}

// Hongo (rgb, alfa fa) sobre la fuente src, que se oscurece st delante del frente
float4 overSource(float4 src, float4 f, float fa, float st)
{
    float3 under = src.rgb * (1.0 - st);
    float oa = fa + src.a * (1.0 - fa);
    float3 rgb = (f.rgb * fa + under * src.a * (1.0 - fa)) / max(oa, 1e-4);
    return float4(rgb, oa);
}

// ---------------------------------------------------------------------------------------------

float4 mainImage(VertData v_in) : TARGET
{
    float2 uv = v_in.uv;
    float2 S = uv_size;
    float t = elapsed_time;
    // En bucle: crece (0–45 %), se queda (45–55 %), se retira (55–95 %) y descansa; sin Retirarse
    // crece en el 80 % y se queda.
    float x = auto_play ? frac(t / max(duration, 0.5)) : saturate(progress * 0.01);
    float P = x;
    if (auto_play)
        P = wither ? saturate(min(x / 0.45, (0.95 - x) / 0.4)) : saturate(x / 0.8);

    float st;
    float4 f = fungus(uv * S, S, P, t, seed, density, st);
    float4 src = image.Sample(textureSampler, uv);
    float fa = f.a * fungus_opacity;
    if (behind) {
        // La fuente (logo) encima del hongo; el hongo nace detras de ella
        float oa = src.a + fa * (1.0 - src.a);
        return float4((src.rgb * src.a + f.rgb * fa * (1.0 - src.a)) / max(oa, 1e-4), oa);
    }
    return overSource(src, f, fa, st * fungus_opacity);
}
