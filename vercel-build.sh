#!/bin/bash
echo "Installing Flutter..."
git clone https://github.com/flutter/flutter.git -b 3.27.1
export PATH="$PATH:`pwd`/flutter/bin"
echo "Running Flutter build web..."
flutter/bin/flutter build web --release
