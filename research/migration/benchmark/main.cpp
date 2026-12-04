#include "suite.hpp"

int64_t MandelbrotRows(int width, int height, int cap, int first_row,
                       int end_row);

int main() { return RunSuite(&MandelbrotRows); }
