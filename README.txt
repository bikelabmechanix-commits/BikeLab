BikeLab build kit
1. sudo ./build.sh                          -> creates BikeLab.iso (+ .sha256)
2. ./test-qemu.sh BikeLab.iso               -> boot test in a VM (BIOS + UEFI)
3. sudo ./flash-bikelab.sh BikeLab.iso /dev/sdX   -> pendrive + encrypted persistence
4. On the booted BikeLab: sudo bikelab-audit
Full instructions: BikeLab_Guide.pdf

No second computer? Build in the cloud (free):
1. Create a free GitHub account, make a NEW PUBLIC repository.
2. Upload every file from this folder (including the hidden .github folder:
   if it will not upload, use Add file > Create new file, type
   .github/workflows/build-bikelab.yml and paste that file's text).
3. Open the Actions tab > "Build ISO" > Run workflow. Wait 40-90 minutes.
4. Open the finished run > Artifacts > BikeLab-ISO > download, unzip -> BikeLab.iso
