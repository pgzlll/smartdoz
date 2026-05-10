
import os
import subprocess

def check_compilation():
    cmd = ["flutter", "analyze", "--no-pub"]
    process = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    stdout, stderr = process.communicate()
    
    for line in stdout.splitlines():
        if "error •" in line:
            print(f"ERROR: {line}")
        elif "warning •" in line:
            print(f"WARNING: {line}")

if __name__ == "__main__":
    check_compilation()
