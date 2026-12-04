#include "suite.hpp"

#include <cinttypes>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <vector>

namespace {
struct Image {
  int width, height, cap, first, end;
  std::int64_t sum = 0, ns = 0;
};

int current_image = 0;

std::int64_t ClockNs() {
  timespec ts;
  if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) std::abort();
  return ts.tv_sec * INT64_C(1000000000) + ts.tv_nsec;
}
}  // namespace

// Only the separate correctness builds call this function.
void RecordPixel(int row, int column, int iterations) {
  std::printf("pixel %d %d %d %d\n", current_image, row, column, iterations);
}

int RunSuite(RowRangeKernel kernel) {
  std::vector<Image> images;
  Image image;
  int fields;
  while ((fields = std::scanf("%d %d %d %d %d", &image.width, &image.height,
                              &image.cap, &image.first, &image.end)) == 5) {
    if (image.width < 2 || image.height < 2 || image.cap < 0 ||
        image.first < 0 || image.end > image.height || image.end < image.first) {
      return 2;
    }
    images.push_back(image);
  }
  if (fields != EOF || images.empty()) return 2;

  const auto start = ClockNs();
  for (auto& task : images) {
    const auto task_start = ClockNs();
    task.sum = kernel(task.width, task.height, task.cap, task.first, task.end);
    task.ns = ClockNs() - task_start;
    ++current_image;
  }
  const auto elapsed = ClockNs() - start;
  for (const auto& task : images) {
    std::printf("case %" PRId64 " %" PRId64 " %" PRId64 "\n", task.sum,
                task.sum % INT64_C(2147483647), task.ns);
  }
  std::fprintf(stderr, "elapsed_ns=%" PRId64 "\n", elapsed);
  return 0;
}
