#!/usr/bin/env bash
if # FIXME: adapt to new installer

# install krita
mkdir -p ~/.local/app
cd ~/.local/app
wget https://download.kde.org/stable/krita/5.2.2/krita-5.2.2-x86_64.appimage
chown +k krita-5.2.2-x86_64.appimage 

# install stable diffusion plugin
mkdir -p ~/.local/share/krita/pykrita
cd ~/.local/share/krita/pykrita
wget https://github.com/Acly/krita-ai-diffusion/releases/download/v1.15.0/krita_ai_diffusion-1.15.0.zip
unzip krita_ai_diffusion-1.15.0.zip -d .
rm krita_ai_diffusion-1.15.0.zip

#
cd ~/.local/venvs
ln -s ~/.local/share/krita/ai_diffusion/server/venv/ comfyUI

#
cd ~/.local/share/krita/ai_diffusion/server/ComfyUI/custom_nodes/
git clone https://github.com/ltdrdata/ComfyUI-Manager
cd ~/.local/share/krita/ai_diffusion/server
source venv/bin/activate
python -m pip install -r ComfyUI/custom_nodes/ComfyUI-Manager/requirements.txt
cd
touch ~/.local/bin/comfyui
echo '#!/bin/bash' >> ~/.local/bin/comfyui
echo 'source ~/.local/share/krita/ai_diffusion/server/venv/bin/activate' >> ~/.local/bin/comfyui
echo 'python ~/.local/share/krita/ai_diffusion/server/ComfyUI/main.py --preview-method auto --cpu' >> ~/.local/bin/comfyui
chmod +x ~/.local/bin/comfyui