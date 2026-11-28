#!/bin/sh
# Compile and run the Tree Visualizer on Linux / macOS (needs JDK 17 or newer)
mkdir -p bin
javac -encoding UTF-8 -d bin $(find src -name "*.java") || exit 1
java -cp bin Main
