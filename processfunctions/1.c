// Q1. Write a C program using fork() to create a child process
// and print the parent and child process IDs.

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    pid_t pid = fork();  // Create child process

    if (pid == 0) {
        // Child process
        printf("Child PID: %d\n", getpid());
        printf("Parent PID: %d\n", getppid());
    }
    else if (pid > 0) {
        // Parent process
        printf("Parent PID: %d\n", getpid());
        printf("Child PID: %d\n", pid);
        wait(NULL);  // Wait for child
    }
    else {
        perror("fork");  // Handle error
    }

    return 0;
}
