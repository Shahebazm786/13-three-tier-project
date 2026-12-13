# PDF Installation Errata

The bundled PDF guides include a generic Ubuntu command that installs `nodejs` and `npm` from the default Ubuntu package repository. On Ubuntu 24.04 this may install Node.js older than this project requires. The application requires Node.js 20 or newer, and the project setup scripts use Node.js 22.

Use the following Node.js 22 installation steps instead of installing `nodejs npm` from the generic `apt install` command:

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt-get install -y nodejs
node --version
npm --version
```

Confirm `node --version` prints `v22.x` before running `npm ci` or `npm test`. npm is included with the Node.js package from NodeSource; do not install it separately from Ubuntu's default repository.

This correction applies to the installation instructions on page 5 of `Cloud-Messenger_19-Phase_Implementation_Guide.pdf`, page 7 of `Cloud-Messenger_3-Tier-DevOps-Project_Infographic.pdf`, and page 4 of `Cloud_Messenger_AWS_Screenshot_EC2_Command_Guide.pdf`.
