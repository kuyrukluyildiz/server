import os
import time
import subprocess

def check_services():
    services = {
        "Docker": "Docker",
        "Ollama": "ollama",
        "n8n": "node"
    }

    status = {}

    for name, proc in services.items():
        try:
            output = subprocess.check_output(f'tasklist | findstr {proc}', shell=True)
            status[name] = "RUNNING"
        except:
            status[name] = "STOPPED"

    return status


def auto_fix(service):
    print(f"[AI FIX] {service} yeniden başlatılıyor...")
    try:
        if service == "Ollama":
            subprocess.Popen("ollama serve", shell=True)
        elif service == "n8n":
            subprocess.Popen("n8n", shell=True)
        elif service == "Docker":
            subprocess.Popen("Docker Desktop", shell=True)
    except:
        print(f"{service} başlatılamadı")


while True:
    print("AI Agent kontrol başlattı...")

    status = check_services()

    for s, state in status.items():
        print(f"{s}: {state}")

        if state == "STOPPED":
            auto_fix(s)

    time.sleep(30)