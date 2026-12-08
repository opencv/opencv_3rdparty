#!/bin/bash -ex
#
# This scripts creates build directory with:
# - ffmpeg source tree (git://source.ffmpeg.org/ffmpeg.git)
# - openh264 source tree (https://github.com/cisco/openh264.git)
# - libvpx source tree (https://chromium.googlesource.com/webm/libvpx.git)

update() {
  DIR=$1
  URL=$2
  TAG=$3
  [[ -d $DIR ]] || git clone $URL $DIR
  (
    cd $DIR
    git fetch -t $URL $TAG
    git checkout $TAG
  ) || exit 1
}

mkdir -p ../build
(
cd ../build
# https://github.com/FFmpeg/FFmpeg/tags
update ffmpeg git://source.ffmpeg.org/ffmpeg.git n7.1
# Windows ARM64 only; x86/x64 stay on n7.1
update ffmpeg9 git://source.ffmpeg.org/ffmpeg.git n9.1
# https://github.com/cisco/openh264/releases
update openh264 https://github.com/cisco/openh264.git v2.5.0
# https://chromium.googlesource.com/webm/libvpx.git
update libvpx https://chromium.googlesource.com/webm/libvpx.git v1.16.0
# https://aomedia.googlesource.com/aom
update aom https://aomedia.googlesource.com/aom v3.14.1
)

# Pack all source code / build scripts
./archive_src.sh

echo "Downloading sources: DONE"
exit 0
