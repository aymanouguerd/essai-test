#!/bin/bash
# Compile core et CPU avec leurs tests C++, puis les joue ensemble. Usage : cpp.sh <dossier aidge>
R=$(readlink -f "$1"); J=$PWD/journaux; mkdir -p "$J" "$PWD/t1" "$PWD/t2"; B=$PWD/build; a=$SECONDS
export CMAKE_CXX_COMPILER_LAUNCHER=ccache CMAKE_C_COMPILER_LAUNCHER=ccache CMAKE_GENERATOR=Ninja CMAKE_BUILD_PARALLEL_LEVEL=4
export LD_LIBRARY_PATH=$B/core/_deps/catch2-build/src:$B/cpu/_deps/catch2-build/src:$B/cpu:$B/core:$LD_LIBRARY_PATH
pip install -q numpy==2.1.3 "scikit-build-core>=0.11" "pybind11>=3.0" pybind11-stubgen
for m in core:core cpu:backend_cpu; do pip install -q --no-deps --force-reinstall --no-build-isolation "$R/aidge/aidge_${m#*:}" -C build-dir="$B/${m%:*}" -C cmake.define.AIDGE_BUILD_TESTING=ON > "$J/build-${m%:*}.log" 2>&1 || { tail -30 "$J/build-${m%:*}.log"; exit 1; }; done
echo "compilé en $((SECONDS-a)) s"; a=$SECONDS
(cd t1; timeout 1200 "$B/core/unit_tests/aidge_core_tests" > "$J/cpp-core.log" 2>&1) & p=$!; (cd t2; timeout 1200 "$B/cpu/unit_tests/aidge_backend_cpu_tests" > "$J/cpp-cpu.log" 2>&1) & q=$!
wait $p; r=$?; wait $q; s=$?
for n in core cpu; do tail -n 3 "$J/cpp-$n.log"; done | tee "$J/cpp-0.bilan"; echo "cpp rc=$r/$s $((SECONDS-a)) s" | tee -a "$J/cpp-0.bilan"; [ $r = 0 ] && [ $s = 0 ]
