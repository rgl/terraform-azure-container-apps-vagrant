#!/bin/bash
set -euxo pipefail

tflint_version='0.66.0' # see https://github.com/terraform-linters/tflint/releases

# install tflint.
wget -q "https://github.com/terraform-linters/tflint/releases/download/v$tflint_version/tflint_linux_amd64.zip"
unzip tflint_linux_amd64.zip
install \
  -m 755 \
  tflint \
  /usr/local/bin
rm tflint tflint_linux_amd64.zip
