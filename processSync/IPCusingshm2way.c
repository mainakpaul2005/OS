
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <sys/wait.h>

int main() {
    int shmid = shmget(IPC_PRIVATE, 1024, IPC_CREAT | 0666);
    char *shm = (char *)shmat(shmid, NULL, 0);

    pid_t pid = fork();

    if (pid == 0) {
        // Child reads parent's message
        sleep(1);
        printf("Child received: %s\n", shm);

        // Child writes its reply
        strcpy(shm, "Hello from Child");
    } else {
        // Parent writes a message
        strcpy(shm, "Hello from Parent");

        wait(NULL);

        // Parent reads child's reply
        printf("Parent received: %s\n", shm);

        shmdt(shm);
        shmctl(shmid, IPC_RMID, NULL);
    }

    if (pid == 0) {
        shmdt(shm);
        _exit(0);
    }

    return 0;
}

