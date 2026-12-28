#include "inputs.h"
int main(void) {
    volatile int arr[32];
    int n = INPUT;
    int target = INPUT2;

    for (int i = 0; i < n; i++) {
        arr[i] = i + 1;
    }

    int left = 0;
    int right = n - 1;

    while (left <= right) {
        int mid = left + ((right - left) >> 1);

        int value = arr[mid];

        if (value == target)
            return mid;
        else if (value < target)
            left = mid + 1;
        else
            right = mid - 1;
    }

    return -1;
}