#include <stdio.h>

#define MAX 100

typedef struct {
    int pid, at, bt, ct, tat, wt;
} Process;

int main(void) {
    Process p[MAX], temp;
    int n, time = 0;
    float avgWT = 0, avgTAT = 0;

    // Read the number of processes
    printf("Enter number of processes: ");
    scanf("%d", &n);

    if (n < 1 || n > MAX) {
        printf("Invalid number of processes.\n");
        return 1;
    }

    // Read arrival time and burst time for each process
    for (int i = 0; i < n; i++) {
        p[i].pid = i + 1;
        printf("Enter AT and BT for P%d: ", i + 1);
        scanf("%d%d", &p[i].at, &p[i].bt);

        if (p[i].at < 0 || p[i].bt <= 0) {
            printf("Invalid arrival or burst time.\n");
            return 1;
        }
    }

    // Sort processes by arrival time
    // Preserve input order when arrival times are equal
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (p[j].at > p[j + 1].at) {
                temp = p[j];
                p[j] = p[j + 1];
                p[j + 1] = temp;
            }
        }
    }

    // Execute processes sequentially using FCFS
    for (int i = 0; i < n; i++) {
        // Advance time if the CPU is idle
        if (time < p[i].at)
            time = p[i].at;

        // Calculate completion time
        time += p[i].bt;
        p[i].ct = time;

        // Calculate turnaround time and waiting time
        p[i].tat = p[i].ct - p[i].at;
        p[i].wt = p[i].tat - p[i].bt;

        // Accumulate times for average calculation
        avgWT += p[i].wt;
        avgTAT += p[i].tat;
    }

    // Display scheduling results
    printf("\nPID\tAT\tBT\tCT\tTAT\tWT\n");

    for (int i = 0; i < n; i++) {
        printf("P%d\t%d\t%d\t%d\t%d\t%d\n",
               p[i].pid, p[i].at, p[i].bt,
               p[i].ct, p[i].tat, p[i].wt);
    }

    // Display average waiting and turnaround times
    printf("\nAverage Waiting Time = %.2f\n", avgWT / n);
    printf("Average Turnaround Time = %.2f\n", avgTAT / n);

    return 0;
}
