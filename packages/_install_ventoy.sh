if # FIXME: adapt to new installer

source ./releases.sh

REPO="https://github.com/ventoy/Ventoy"
VERSION_TAG=$(ghget_latest_release_tag "$REPO")
VERSION=$(extract_version_scheme "$VERSION_TAG")
ASSET=$(str::filter_url "$(ghget_latest_release_assets $REPO)" "tar.gz")

echo "repo: $REPO"
echo "version tag: $VERSION_TAG"
echo "version: $VERSION"
echo "asset: $ASSET"
echo ""
echo "downloading and unrolling archive..."

./unroll "$ASSET" '/tmp/ventoy'

touch ~/.local/bin/ventoy 
echo '#!/bin/bash' >> ~/.local/bin/ventoy 
echo "cd $HOME/.local/bin/ventoy-$VERSION/" >> ~/.local/bin/ventoy 
echo 'exec ./Ventoy2Disk.sh $@' >> ~/.local/bin/ventoy
chmod +x ~/.local/bin/ventoy

# sudo umount /dev/sda
# sudo ventoy -i /dev/sda
