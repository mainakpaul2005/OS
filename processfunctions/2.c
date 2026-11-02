// Q2. Write a C program to demonstrate an orphan process
// and explain how orphan processes can be prevented.

#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>

int main() {
    pid_t pid = fork();  // Create child process

    if (pid == 0) {
        sleep(3);  // Allow parent to terminate first

        printf("Child PID: %d\n", getpid());
        printf("New Parent PID: %d\n", getppid());
    }
    else if (pid > 0) {
        printf("Parent exiting. PID: %d\n", getpid());
        exit(0);  // Parent terminates
    }

    return 0;
}
