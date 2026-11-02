// Q. Create a process chain P1 -> P2 -> P3 using fork() and exec().

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>

int main() {
    // P1 creates P2
    pid_t pid = fork();

    if (pid == 0) {
        // Execute P2 program
        execl("./P2.out", "P2.out", NULL);
        perror("execl");
    }
    else if (pid > 0) {
        printf("P1: PID = %d\n", getpid());
        wait(NULL);  // Wait for P2
    }
    else {
        perror("fork");
    }

    return 0;
}
