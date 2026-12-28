#include "inputs.h"
int recursiveFibonacci(int n){
    if(n <= 1){
        return n;
    }
    return recursiveFibonacci(n-1) + recursiveFibonacci(n-2);
}




int main(void){
    return recursiveFibonacci(INPUT);
}