-- ==========================================
-- Configuraciones personales de Hyprland
-- ==========================================

-- Atajos personalizados
require("hypr-user.keybinds")

-- Reglas de ubicación de aplicaciones
require("hypr-user.workspace-rules")

-- Modulos de Hardware
require("hypr-user.hardware")

-- Modulo de utilidades
require("hypr-user.utilities")

-- Inicio automático de aplicaciones personales
require("hypr-user.autostart")

-- Evitar eventos duplicados de brillo del dispositivo ACPI.
-- Las teclas Fn siguen funcionando desde el teclado principal.
hl.device({
    name = "video-bus",
    keybinds = false,
})

-- ==========================================
-- Monitores
-- ==========================================

-- HDMI: espejo del portátil en el televisor.
hl.monitor({
    output = "HDMI-A-1",
    mode = "1920x1080@60",
    position = "0x0",
    scale = 1,
    mirror = "eDP-1",
})

-- ==========================================
-- Distribuciones de teclado personales
-- ==========================================

hl.config({
    input = {
        kb_layout = "latam,us",
        kb_variant = ",",
    },
})
