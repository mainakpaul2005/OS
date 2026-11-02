// Q3. Write a C program to demonstrate a zombie process
// and explain how zombie processes can be prevented.

#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>
#include <sys/wait.h>

int main() {
    pid_t pid = fork();  // Create child process

    if (pid == 0) {
        printf("Child exiting. PID: %d\n", getpid());
        exit(0);  // Child terminates
    }
    else if (pid > 0) {
        printf("Parent PID: %d\n", getpid());
        printf("Child PID: %d\n", pid);

        sleep(20);  // Delay collecting child status

        wait(NULL);  // Reap the terminated child
        printf("Zombie reaped.\n");
    }

    return 0;
}
