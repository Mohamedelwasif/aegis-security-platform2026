# Aegis Security Platform - Deployment Guide

This guide explains how to package the Aegis Security Platform into an OVA file for deployment on VMware, or how to deploy it manually on a Linux server.

## Method 1: Automated OVA Generation (Recommended)

We use **Packer** to automate the creation of a production-ready Ubuntu VM with the application pre-installed and configured to start on boot.

### Prerequisites
1.  **Packer**: [Install HashiCorp Packer](https://developer.hashicorp.com/packer/install).
2.  **VMware Workstation Pro / Player** (for building the VMware image).
    *   *Note: If you do not have VMware installed on the build machine, you can modify the template to use `virtualbox-iso` if you have VirtualBox.*

### Steps to Build OVA

1.  **Navigate to the Packer directory**:
    ```bash
    cd deployment/packer
    ```

2.  **Initialize Packer** (downloads necessary plugins):
    ```bash
    packer init vmware-iso.pkr.hcl
    ```

3.  **Build the Image**:
    ```bash
    packer build vmware-iso.pkr.hcl
    ```
    *   This process will:
        *   Download the Ubuntu 22.04 ISO.
        *   Launch a temporary VM.
        *   Install Docker and Docker Compose.
        *   Copy the application source code into the VM.
        *   Configure a systemd service (`aegis.service`) to auto-start the app.
        *   Export the VM as an OVA file in the `output-vmware` directory.

4.  **Deploy**:
    *   Take the generated `.ova` file from `deployment/packer/output-vmware`.
    *   Import it into your internal VMware ESXi or Workstation environment.
    *   Start the VM. The application will be available on port `80` (Frontend) and `8000` (Backend).

---

## Method 2: Manual Deployment (Scripted)

This method follows the specific "AEGIS Structure" configuration (`/opt/aegis`).

1.  **Provision a VM**:
    *   Create a new VM with **Ubuntu 22.04 LTS**.
    *   Ensure it has at least 4GB RAM and 2 CPUs.

2.  **Transfer Files**:
    *   Copy the `deployment/scripts/setup_vm.sh` script to your VM.
    *   Copy the `src/backend` folder, `requirements.txt`, and `aegis-frontend/dist` folder to the VM (or clone the repo).

3.  **Run the Setup Script**:
    ```bash
    # Make the script executable
    chmod +x setup_vm.sh
    
    # Run it (this handles installation, file movement to /opt/aegis, and startup)
    ./setup_vm.sh
    ```

4.  **Verify**:
    *   Frontend: `http://<vm-ip-address>:80`
    *   Backend: `http://<vm-ip-address>:8000`

---

## Method 3: Convert Existing VM to OVA (PowerShell)

If you have already manually created a VM (e.g., at `C:\VMs\AEGIS\AEGIS.vmx`) and want to convert it to an OVA file using VMware OVF Tool.

1.  **Run the Conversion Script**:
    We have provided a PowerShell script to automate the `ovftool` command.
    
    ```powershell
    .\deployment\scripts\build_ova.ps1
    ```

    *   **Default Source**: `C:\VMs\AEGIS\AEGIS.vmx`
    *   **Default Output**: `C:\OVA\AEGIS_Government_Edition.ova`
    *   **Default Tool Path**: `C:\Program Files\VMware\VMware OVF Tool\ovftool.exe`

    You can also specify custom paths:
    ```powershell
    .\deployment\scripts\build_ova.ps1 -VmxPath "C:\MyVMs\App.vmx" -OvaPath "C:\Dist\App.ova"
    ```

---

## Configuration Notes

*   **Network**: The OVA is configured to use DHCP. Ensure your internal network assigns an IP address.
*   **Credentials**: The default SSH user is `ubuntu` with password `ubuntu`. **Change this immediately after first login.**
*   **Ports**:
    *   **80**: Web Interface
    *   **8000**: API
