idf_component_register(
    SRCS "main.c"
    INCLUDE_DIRS "."
    # Embed TLS certificates as binary data in firmware image
    # CRA Art 13.1.d — Certificates stored in firmware, not on external storage
    EMBED_TXTFILES
        "certs/ca.crt"
        "certs/esp32-device-001.crt"
        "certs/esp32-device-001.key"
)

# Secure compiler flags
# Helps catch common buffer overflows and undefined behavior at compile time
target_compile_options(${COMPONENT_LIB} PRIVATE
    -Wall
    -Wextra
    -Wformat=2
    -Wstack-usage=512
)
