function imprimir --description 'Valida red poderoso, detecta impresora, configura opciones e imprime un archivo'
    # 0. Parsear flags opcionales
    argparse 's/sencilla' 'd/doble' 'b/bn' 'c/color' 'h/help' -- $argv
    or return 1

    if set -q _flag_help
        echo "Uso: imprimir [-s|--sencilla | -d|--doble] [-b|--bn | -c|--color] <archivo>"
        echo "  Por defecto: doble cara (-d) y color (-c), tamaño Carta y ajuste a página."
        return 0
    end

    # Validar archivo de entrada
    if test (count $argv) -lt 1
        set_color red
        echo "❌ ERROR: Debes indicar la ruta del archivo a imprimir."
        echo "   Ejemplo: imprimir documento.pdf"
        set_color normal
        return 1
    end

    set -l archivo $argv[1]
    if not test -f "$archivo"
        set_color red
        echo "❌ ERROR: No se encontró el archivo '$archivo'."
        set_color normal
        return 1
    end

    # Definir modo de caras (default: doble cara, sin OptionDuplex)
    set -l lado_opts -o Duplex=DuplexNoTumble -o sides=two-sided-long-edge
    set -l label_caras "Doble cara"
    if set -q _flag_sencilla
        set lado_opts -o Duplex=None -o sides=one-sided
        set label_caras "Sencilla"
    end

    # Definir modo de color (default: color; bn: KGray)
    set -l color_opts -o print-color-mode=color -o ColorModel=RGB
    set -l label_color "Color"
    if set -q _flag_bn
        set color_opts -o print-color-mode=monochrome -o ColorModel=KGray
        set label_color "Blanco y negro (KGray)"
    end

    # 1. Advertencia visual de red
    set_color yellow
    echo "⚠️  Recuerda: La red debe ser \"poderoso\", NO \"poderoso 2.4\" ni \"poderoso 5.0\"."
    set_color normal

    # 2. Obtener IP de wlan0
    set -l ip_actual (ip -o -4 addr show dev wlan0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)

    # 3. Validar red 192.168.10.X
    if not string match -q "192.168.10.*" "$ip_actual"
        set_color red
        echo "❌ ERROR: No estás en la red correcta."
        echo "   Tu IP actual es: '$ip_actual' (Debería ser 192.168.10.X)"
        echo "   Por favor, conéctate a \"poderoso\" e inténtalo de nuevo."
        set_color normal
        return 1
    end

    # 4. Detectar impresora automáticamente (priorizando HP_Officejet_Pro_8620 y excluyendo fax)
    set -l impresora ""
    if lpstat -p HP_Officejet_Pro_8620 >/dev/null 2>&1
        set impresora "HP_Officejet_Pro_8620"
    else
        set impresora (lpstat -d 2>/dev/null | awk -F': ' '{print $2}' | string trim)
        if test -z "$impresora" -o "$impresora" = "no system default destination"
            set impresora (lpstat -a 2>/dev/null | grep -iv "fax" | awk '{print $1}' | head -n 1)
        end
    end

    if test -z "$impresora"
        set_color red
        echo "❌ ERROR: No se encontró ninguna impresora configurada en CUPS."
        set_color normal
        return 1
    end

    set_color green
    echo "✅ Red verificada (IP: $ip_actual) | Impresora: $impresora"
    echo "🖨️  Modo: $label_caras + $label_color + Carta + Ajustar a la página..."
    set_color normal

    # 5. Reactivar la cola si quedó deshabilitada por un error previo
    if lpstat -p "$impresora" 2>/dev/null | grep -q "disabled"
        set_color yellow
        echo "🔄 Impresora deshabilitada en CUPS. Reactivando '$impresora'..."
        set_color normal
        cupsenable "$impresora" 2>/dev/null; or sudo cupsenable "$impresora" 2>/dev/null
    end

    # 6. Ejecutar impresión
    lp -d "$impresora" \
        -o PageSize=Letter \
        -o fit-to-page \
        $lado_opts \
        $color_opts \
        "$archivo"
end