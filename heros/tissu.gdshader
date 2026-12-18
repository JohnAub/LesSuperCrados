shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Le masque d'accroche peint dans les UV suit la peau pendant les poses.
// Les yeux et les quenottes restent lisibles, même en pleine déconfiture.
uniform vec4 teinte : source_color = vec4(1.0,1.0,1.0,0.0);
uniform float salete : hint_range(0.0,1.0) = 0.0;
uniform float humidite : hint_range(0.0,1.0) = 0.0;
uniform float pression : hint_range(0.0,1.0) = 1.0;

uniform bool flexible = true;

void vertex() {
    // Ranger le tuyau quand le lanceur est décroché. Les sommets de son ruban
    // se confondent alors en un point et ne produisent plus de fragments.
    if (!flexible && UV.x > .6) {
        VERTEX = vec3(0.);
    }
}

void fragment() {
    float type = floor(UV.x * 10.0);
    vec3 couleur = COLOR.rgb;
    if (type == 1.) {
        couleur = mix(couleur, teinte.rgb * clamp(max(max(couleur.r,couleur.g),couleur.b) * 1.1 + 0.09,0.5,1.1),teinte.a);
    }
    float vernis = float(type == 2.);
    float lumiere = float(type == 5.);
    float bord = smoothstep(.33,.90, 1.0 - clamp(dot(NORMAL,VIEW),0.0,1.0));
    float masque = max(UV.y,0.0) + salete * .49 - .887;
    float tache = smoothstep(-.012,.011,masque) * min(salete*12.,1.) * float(type < 4.);
    vec3 chocolat = mix(vec3(.128,.032,.011),vec3(.445,.144,.034),clamp(masque*3.0,0.,1.));
    ALBEDO = mix(couleur,chocolat,tache) * mix(vec3(1.),vec3(.86,.91,.94),humidite);
    ROUGHNESS = mix(mix(.66 - .29*vernis,.26,tache),.18,humidite);
    METALLIC = .44 * vernis * (1.-tache);
    SPECULAR = .29 + .09 * tache + .29 * humidite;
    RIM = .22; RIM_TINT = .42;
    EMISSION = couleur * (.027 + .052 * bord + lumiere * (.35 + .21 * (1.-pression) * sin(11.0 * TIME)));
}
