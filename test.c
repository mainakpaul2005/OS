#include<stdio.h>
#include<unistd.h>
#include<stdlib.h>
#include<sys/types.h>

int main() {

        pid_t p1 = fork();

        if (p1 < 0) {
                // fork returns a negative value if it fails
                perror("Fork failed");
                return 1;
        }
        else if (p1 == 0) {
                // fork returns 0 inside the child process
                printf("Child Process!! (PID: %d, Parent PID: %d)\n", getpid(), getppid());
        }
        else {
                // fork returns the positive Child PID inside the parent process
                printf("Parent Process!! (PID: %d, Created Child PID: %d)\n", getpid(), p1);
        }

        return 0;
}

