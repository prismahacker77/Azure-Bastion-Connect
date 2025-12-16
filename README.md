# Azure Bastion Connect

<div align="center">

![Azure Bastion](https://img.shields.io/badge/Azure-Bastion-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**A beautiful, interactive PowerShell tool for connecting to Azure Linux VMs via Azure Bastion**

*Simplify your Azure Bastion SSH connections with style and elegance*

[Features](#-features) • [Installation](#-installation) • [Usage](#-usage) • [Prerequisites](#-prerequisites) • [FAQ](#-faq)

</div>

---

## 🎯 Overview

**Azure Bastion Connect** is an interactive PowerShell script that simplifies connecting to Azure Linux VMs using Azure Bastion's native client capability. No more memorizing complex Azure CLI commands or dealing with resource IDs—just answer a few prompts and you're connected!

### Why Use This Tool?

- 🎨 **Beautiful UI**: ASCII art banners and color-coded prompts make the experience delightful
- 🚀 **Simple**: Answer prompts instead of memorizing complex commands
- 🔒 **Secure**: Uses Azure Bastion for zero-trust network access (no public IPs needed)
- 🧹 **Clean**: Automatically suppresses Python deprecation warnings from Azure CLI
- 🛡️ **Safe**: Validates inputs, checks prerequisites, and handles errors gracefully
- 💡 **Smart**: Auto-discovers VMs by name or IP address across resource groups

---

## ✨ Features

### Interactive Experience
- Step-by-step guided prompts with visual progress indicators
- Real-time validation of Azure CLI installation and extensions
- Smart VM discovery by name or private IP address
- Automatic SSH key permission fixes
- Connection summary review before connecting

### Technical Capabilities
- ✅ Supports VM name or private IP address targeting
- ✅ Works across different resource groups (Bastion ≠ VM RG)
- ✅ Auto-resolves VM resource IDs
- ✅ Validates SSH key paths and permissions
- ✅ Suppresses Azure CLI Python warnings
- ✅ Comprehensive error handling with helpful messages

---

## 📋 Prerequisites

Before using this tool, ensure you have:

### 1. Azure CLI
```bash
# Check if installed
az --version

# Install if needed (macOS)
brew install azure-cli

# Install if needed (Windows)
# Download from: https://aka.ms/installazurecli
```

### 2. Azure CLI Extensions
```bash
# Install Bastion extension
az extension add --name bastion

# Install SSH extension
az extension add --name ssh
```

### 3. Azure Bastion Configuration
- Azure Bastion deployed in the **same Virtual Network** as your target VMs
- Bastion must use **Standard SKU** (not Basic)
- **Native Client Support** enabled on your Bastion host
  - *Configuration* → *Advanced* → Enable "Native Client Support"

### 4. SSH Key
- Private SSH key file for your Azure VM
- Default username is `azureuser` (configurable)

---

## 🚀 Installation

### Option 1: Clone the Repository
```bash
git clone https://github.com/yourusername/Azure-Bastion-Connect.git
cd Azure-Bastion-Connect
```

### Option 2: Download Script Directly
```bash
curl -O https://raw.githubusercontent.com/yourusername/Azure-Bastion-Connect/main/Connect-AzureBastionVM.ps1
```

### Option 3: PowerShell Gallery (Coming Soon)
```powershell
Install-Script -Name Connect-AzureBastionVM
```

---

## 💻 Usage

### Basic Usage

Simply run the script and follow the prompts:

```powershell
./Connect-AzureBastionVM.ps1
```

### Example Session

```
╔═══════════════════════════════════════════════════════════════════════════╗
║                                                                           ║
║     █████╗ ███████╗██╗   ██╗██████╗ ███████╗                            ║
║    ██╔══██╗╚══███╔╝██║   ██║██╔══██╗██╔════╝                            ║
║    ███████║  ███╔╝ ██║   ██║██████╔╝█████╗                              ║
║    ██╔══██║ ███╔╝  ██║   ██║██╔══██╗██╔══╝                              ║
║    ██║  ██║███████╗╚██████╔╝██║  ██║███████╗                            ║
║                                                                           ║
║              ██████╗  █████╗ ███████╗████████╗██╗ ██████╗ ███╗   ██╗    ║
║              ██╔══██╗██╔══██╗██╔════╝╚══██╔══╝██║██╔═══██╗████╗  ██║    ║
║              ██████╔╝███████║███████╗   ██║   ██║██║   ██║██╔██╗ ██║    ║
║              ██╔══██╗██╔══██║╚════██║   ██║   ██║██║   ██║██║╚██╗██║    ║
║              ██████╔╝██║  ██║███████║   ██║   ██║╚██████╔╝██║ ╚████║    ║
║                                                                           ║
║                      Native Client SSH Connection Tool                   ║
╚═══════════════════════════════════════════════════════════════════════════╝

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 1: Prerequisites Check                                             │
└─────────────────────────────────────────────────────────────────────────┘

  🔍 Checking Azure CLI installation...
  ✓ Azure CLI detected: v2.55.0
  🔍 Checking required Azure CLI extensions...
  ✓ Bastion extension installed
  ✓ SSH extension installed

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 2: Bastion Configuration                                           │
└─────────────────────────────────────────────────────────────────────────┘

  💡 Tip: Use 'az network bastion list -o table' to discover Bastion hosts

  ➤ Bastion Resource Group Name: production-network-rg
  ➤ Bastion Host Name: prod-bastion

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 3: Target VM Configuration                                         │
└─────────────────────────────────────────────────────────────────────────┘

  💡 Tip: Use 'az vm list -o table' to list available VMs

  ➤ VM Name or Private IP Address: web-server-01
  ➤ VM Resource Group (leave blank to search all):

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 4: Resolving VM Identity                                           │
└─────────────────────────────────────────────────────────────────────────┘

  🔍 Resolving VM resource ID...
  ✓ VM Resource ID resolved

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 5: SSH Authentication Setup                                        │
└─────────────────────────────────────────────────────────────────────────┘

  ➤ SSH Username [azureuser]:
  ➤ SSH Private Key Path: ~/.ssh/azure_vm_key.pem
  🔍 Validating SSH key...
  ✓ SSH key validated

┌─────────────────────────────────────────────────────────────────────────┐
│ STEP 6: Ready to Connect                                                │
└─────────────────────────────────────────────────────────────────────────┘

╔═══════════════════════════════════════════════════════════════════════════╗
║                         CONNECTION SUMMARY                                ║
╚═══════════════════════════════════════════════════════════════════════════╝

  Bastion Name         : prod-bastion
  Bastion RG           : production-network-rg
  Target VM            : web-server-01
  VM Resource ID       : /subscriptions/.../resourceGroups/.../providers/...
  SSH Username         : azureuser
  SSH Key Path         : /Users/nick/.ssh/azure_vm_key.pem

  ⚡ Press any key to initiate connection or Ctrl+C to cancel...

╔═══════════════════════════════════════════════════════════════════════════╗
║                      INITIATING BASTION CONNECTION                        ║
╚═══════════════════════════════════════════════════════════════════════════╝

  🚀 Establishing secure tunnel through Azure Bastion...

[SSH session starts...]
```

---

## 🔧 Configuration

### Default Values

The script uses sensible defaults that can be customized:

| Parameter | Default Value | Description |
|-----------|--------------|-------------|
| SSH Username | `azureuser` | Default Azure Linux username |
| SSH Key Permissions | `600` | Auto-fixed if incorrect |

### Environment Variables

The script automatically manages environment variables:
- `PYTHONWARNINGS`: Set to suppress Azure CLI deprecation warnings

---

## 📖 How It Works

1. **Prerequisites Check**: Validates Azure CLI and required extensions
2. **Bastion Discovery**: Prompts for Bastion name and resource group
3. **VM Targeting**: Accepts VM name or IP, auto-discovers resource ID
4. **SSH Configuration**: Validates SSH key path and permissions
5. **Connection Summary**: Shows all parameters for review
6. **Secure Connection**: Establishes tunnel through Azure Bastion

### Behind the Scenes

The script executes the following Azure CLI command:

```bash
az network bastion ssh \
  --name "bastion-name" \
  --resource-group "bastion-rg" \
  --target-resource-id "/subscriptions/.../resourceGroups/.../providers/..." \
  --auth-type "ssh-key" \
  --username "azureuser" \
  --ssh-key "/path/to/key.pem"
```

---

## 🐛 Troubleshooting

### Common Issues

#### "Azure CLI not found"
```bash
# Install Azure CLI
brew install azure-cli  # macOS
# or visit: https://aka.ms/installazurecli
```

#### "Bastion extension missing"
```bash
az extension add --name bastion
az extension add --name ssh
```

#### "SSH key has overly permissive permissions"
The script automatically fixes this, but you can manually run:
```bash
chmod 600 /path/to/your/key.pem
```

#### "Could not find VM"
- Ensure the VM name is correct
- Try specifying the VM resource group explicitly
- Check if you're logged into the correct Azure subscription:
  ```bash
  az account show
  az account set --subscription "your-subscription-name"
  ```

#### "Native Client Support not enabled"
Navigate to your Bastion resource in Azure Portal:
1. Go to **Configuration**
2. Under **Tier**, ensure **Standard** is selected
3. Enable **Native Client Support**
4. Click **Apply**

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Setup

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Built for the Azure community
- Inspired by the need to simplify Azure Bastion native client connections
- Uses [Azure CLI](https://docs.microsoft.com/en-us/cli/azure/) and [Azure Bastion](https://docs.microsoft.com/en-us/azure/bastion/)

---

## 📞 Support

- 📚 [Azure Bastion Documentation](https://learn.microsoft.com/en-us/azure/bastion/native-client)
- 🐛 [Report Issues](https://github.com/yourusername/Azure-Bastion-Connect/issues)
- 💡 [Request Features](https://github.com/yourusername/Azure-Bastion-Connect/issues/new)

---

<div align="center">

**Made with ❤️ for Azure administrators everywhere**

⭐ Star this repo if you find it useful!

</div>
