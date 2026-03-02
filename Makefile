CXX = g++
CXXFLAGS = -std=c++17 -Wall -Wextra -I firmware/include

.PHONY: test sim clean

test: tests/test_gimbal.cpp firmware/include/gimbal_control.h
	$(CXX) $(CXXFLAGS) -o tests/test_gimbal tests/test_gimbal.cpp
	./tests/test_gimbal

sim:
	python3 sim/gimbal_sim.py

clean:
	rm -f tests/test_gimbal
