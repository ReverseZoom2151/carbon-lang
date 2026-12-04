#pragma once

#include <stdint.h>

// Sum the weighted iterations over [first_row, end_row) in the full image.
using RowRangeKernel = int64_t (*)(int width, int height, int cap,
                                   int first_row, int end_row);
int RunSuite(RowRangeKernel kernel);
