#pragma once

using PairKernel = int (*)(int, int, int, int);
int RunPairs(PairKernel kernel);
