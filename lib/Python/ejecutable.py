import os
import time
import subprocess
import shutil
import re
import sys
from colorama import init, Fore, Style

# Inicializar colores para la terminal
init()

COLOR_INFO = Fore.CYAN
COLOR_INPUT = Fore.YELLOW
COLOR_SUCCESS = Fore.GREEN
COLOR_ERROR = Fore.RED
COLOR_DEBUG = Fore.MAGENTA
COLOR_WARNING = Fore.YELLOW

# 1. DETECCIÓN DEL SDK DE FLUTTER
flutter_path = shutil.which("flutter")

if flutter_path is None:
    print(f"{COLOR_ERROR}Error: No se encontró Flutter en el PATH.{Style.RESET_ALL}")
    exit(1)

# --- FUNCIONES DE APOYO ---

def get_virtualenv_path(project_path):
    """Busca y retorna la ruta del entorno virtual si existe."""
    venv_name = "virtualización"
    venv_path = os.path.join(project_path, venv_name)
    if os.path.exists(venv_path):
        if os.name == 'nt':
            return os.path.join(venv_path, "Scripts", "activate.bat")
        return os.path.join(venv_path, "bin", "activate")
    return None

def get_available_terminal():
    """Detecta el terminal instalado y su bandera correspondiente (Prioriza QTerminal)."""
    terminals = [
        ('qterminal', '-e'),
        ('gnome-terminal', '--'),
        ('konsole', '-e'),
        ('xfce4-terminal', '--command'),
        ('xterm', '-e')
    ]
    for term, flag in terminals:
        if shutil.which(term):
            return term, flag
    return None, None

def show_header(title):
    print(f"\n{COLOR_INFO}=== {title.upper()} ==={Style.RESET_ALL}\n")

def run_command(command):
    try:
        result = subprocess.run(command, capture_output=True, text=True)
        return result.returncode == 0, result.stdout if result.returncode == 0 else result.stderr
    except Exception as e:
        return False, str(e)

# --- GESTIÓN DE PROYECTO ---

def search_and_remove_ui_web(folder_path):
    """Limpia referencias problemáticas de dart:ui_web."""
    lib_path = os.path.join(folder_path, "lib")
    if not os.path.exists(lib_path): return
    
    print(f"{COLOR_INFO}Limpiando 'dart:ui_web' en /lib...{Style.RESET_ALL}")
    for root, _, files in os.walk(lib_path):
        for file in files:
            if file.endswith(".dart"):
                file_path = os.path.join(root, file)
                with open(file_path, 'r') as f:
                    lines = f.readlines()
                with open(file_path, 'w') as f:
                    for line in lines:
                        if "dart:ui_web" not in line: f.write(line)

def get_devices():
    """Obtiene la lista de dispositivos conectados mediante Flutter."""
    result = subprocess.run([flutter_path, "devices"], capture_output=True, text=True)
    devices = []
    for line in result.stdout.splitlines():
        if "•" in line and not line.startswith("Found"):
            devices.append(line.strip())
    return devices

# --- LANZAMIENTO DE PROCESOS ---

def launch_in_terminal(device_id, project_path):
    """
    Lanza Flutter en una terminal independiente que sobrevive al cierre del script.
    """
    terminal, flag = get_available_terminal()
    if not terminal:
        print(f"{COLOR_ERROR}No se encontró un terminal compatible.{Style.RESET_ALL}")
        return False

    activate_script = get_virtualenv_path(project_path)
    
    # Construcción de comandos con manejo de rutas
    cmd_cd = f'cd "{project_path}"'
    cmd_venv = f' && source "{activate_script}"' if activate_script else ""
    
    # Bucle infinito para que la terminal no se cierre si se pierde la conexión
    flutter_cmd = (
        f"{cmd_cd}{cmd_venv} && "
        f"while true; do "
        f'echo -e "{COLOR_INFO}Iniciando App en {device_id}...{Style.RESET_ALL}"; '
        f"{flutter_path} run -d {device_id}; "
        f'echo -e "\\n{COLOR_WARNING}Conexión perdida o App cerrada. Reiniciando en 3s...{Style.RESET_ALL}"; '
        f"sleep 3; "
        f"done; exec bash"
    )

    try:
        # start_new_session=True independiza la ventana del script actual
        subprocess.Popen(
            [terminal, flag, "bash", "-c", flutter_cmd],
            start_new_session=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
        return True
    except Exception as e:
        print(f"{COLOR_ERROR}Error al lanzar terminal: {e}{Style.RESET_ALL}")
        return False

# --- MENÚS ---

def show_adb_tools():
    while True:
        show_header("Herramientas ADB")
        print("1. Listar dispositivos\n2. Modo TCP/IP (5555)\n3. Conectar WiFi\n4. Reiniciar Servidor\n5. Volver")
        c = input(f"\n{COLOR_INPUT}Selecciona: {Style.RESET_ALL}")
        if c == "1": print(run_command(["adb", "devices"])[1])
        elif c == "2": run_command(["adb", "tcpip", "5555"]); print("Modo TCP/IP activado.")
        elif c == "3": 
            ip = input("IP del dispositivo: ")
            print(run_command(["adb", "connect", f"{ip}:5555"])[1])
        elif c == "4": run_command(["adb", "kill-server"]); run_command(["adb", "start-server"]); print("Reset OK.")
        elif c == "5": break
        input("\nPresiona Enter...")

# --- FLUJO PRINCIPAL ---

def main():
    show_header("Flutter Multi-Device Manager")
    
    while True:
        ruta = input(f"{COLOR_INPUT}Ruta del proyecto:{Style.RESET_ALL}\n").strip()
        if os.path.exists(os.path.join(ruta, "pubspec.yaml")):
            break
        print(f"{COLOR_ERROR}Ruta inválida. No se encontró pubspec.yaml{Style.RESET_ALL}")

    while True:
        show_header("Menú Principal")
        print("1. Ejecutar en un dispositivo (Terminal actual)")
        print("2. Ejecutar en múltiples dispositivos (Terminales independientes)")
        print("3. Herramientas ADB")
        print("4. Salir")
        
        opcion = input(f"\n{COLOR_INPUT}Opción: {Style.RESET_ALL}")

        if opcion in ["1", "2"]:
            search_and_remove_ui_web(ruta)
            devices = get_devices()
            
            if not devices:
                print(f"{COLOR_ERROR}No hay dispositivos conectados.{Style.RESET_ALL}")
                continue

            print(f"\n{COLOR_INFO}Dispositivos encontrados:{Style.RESET_ALL}")
            for i, d in enumerate(devices, 1): print(f"{i}. {d}")
            
            sel = input(f"\n{COLOR_INPUT}Selecciona (ej: 1 o 1,2): {Style.RESET_ALL}")
            indices = [int(x.strip()) - 1 for x in sel.split(',')]
            
            for idx in indices:
                if 0 <= idx < len(devices):
                    dev_id = devices[idx].split('•')[1].strip()
                    if opcion == "1":
                        subprocess.run([flutter_path, "run", "-d", dev_id], cwd=ruta)
                    else:
                        if launch_in_terminal(dev_id, ruta):
                            print(f"{COLOR_SUCCESS}Lanzado con éxito en terminal separada.{Style.RESET_ALL}")
            
            if opcion == "2": time.sleep(2)

        elif opcion == "3":
            show_adb_tools()
        elif opcion == "4":
            print("Saliendo..."); break

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\nProceso finalizado por el usuario.")