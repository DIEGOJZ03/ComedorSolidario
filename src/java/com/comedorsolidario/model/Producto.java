package com.comedorsolidario.model;
import java.text.Normalizer;
import java.util.List;
import java.util.Locale;
public class Producto {
    /**
     * Palabras que identifican utensilios, menaje y equipos de cocina.
     * La categoría se deduce del nombre: la tabla productos no guarda una columna de categoría.
     */
    private static final List<String> PALABRAS_UTENSILIOS = List.of(
        "utensilio", "olla", "sarten", "cacerola", "perol", "tetera", "hervidor",
        "plato", "taza", "vaso", "jarra", "tazon", "bowl", "bandeja", "azafate",
        "cubierto", "cuchara", "cucharon", "tenedor", "cuchillo", "espumadera",
        "colador", "cernidor", "rallador", "pelador", "abrelatas", "tabla de picar", "rodillo",
        "batidor", "pinza", "taper", "tupper", "recipiente", "tacho", "balde",
        "cocina", "hornilla", "horno", "licuadora", "batidora", "refrigeradora", "congeladora",
        "balon de gas", "mandil", "delantal", "guante", "secador", "repasador", "servilleta",
        "menaje", "termo", "vajilla", "mesa", "silla"
    );

    private int id;
    private String nombre;
    private String descripcion;
    private String unidad;
    private String estado;
    public Producto() {}
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }
    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }
    public String getUnidad() { return unidad; }
    public void setUnidad(String unidad) { this.unidad = unidad; }
    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }

    /** ALIMENTOS o UTENSILIOS, deducido del nombre del producto. */
    public String getCategoria() { return categoriaDe(nombre); }

    public static String categoriaDe(String nombre) {
        String texto = " " + Normalizer.normalize(nombre == null ? "" : nombre, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "").toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", " ").trim() + " ";
        for (String palabra : PALABRAS_UTENSILIOS) {
            // Inicio de palabra; admite plurales (ollas, platos, cucharas, sartenes).
            if (texto.contains(" " + palabra)) return "UTENSILIOS";
        }
        return "ALIMENTOS";
    }
}
