shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Le premier plan occupe 2 % du tampon de profondeur inversé, au plus près
// de la caméra. Le test Z reste actif entre le canon, les doigts et le gant.
// Aucun viewport supplémentaire, et aucun de ces objets ne projette d'ombre.
uniform vec4 couleur_gant : source_color = vec4(1.,.75,.12,1.);
uniform vec4 couleur_manche : source_color = vec4(1.,.1,.08,1.);
uniform float flash = 0.0;
uniform float charge = 1.0;

void vertex() {
    POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.);
    POSITION.z = mix(POSITION.z, POSITION.w, .98);
}

void fragment() {
    float type = floor(UV.x*10.);
    vec3 couleur = COLOR.rgb;
    if (type == 7.) {
        couleur = couleur_gant.rgb * (.25 + .75 * COLOR.r);
    } else if (type == 8.) {
        couleur = couleur_manche.rgb * (.27 + .84 * COLOR.r);
    } else if (type == 5.) {
        couleur = mix(vec3(1.,.024,.012),couleur,smoothstep(.04,.48,charge));
    }
    float acier = float(type == 2.);
    ALBEDO = couleur;
    METALLIC = acier*.36;
    ROUGHNESS = .51 - acier*.22;
    RIM = .18;
    SPECULAR = .29;
    EMISSION = couleur * (.154 + .66 * float(type == 5.)) + vec3(1.,.48,.06) * flash * .24;
}
