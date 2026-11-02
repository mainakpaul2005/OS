#include <stdio.h>

#define MAX 100

typedef struct {
    int pid, at, bt, remaining, ct, tat, wt;
} Process;

int main(void) {
    Process p[MAX];
    int order[MAX], queue[MAX + 1];
    int n, quantum, time = 0, completed = 0;
    int front = 0, rear = 0, next = 0;
    int capacity;
    float avgWT = 0, avgTAT = 0;

    // Read the number of processes
    printf("Enter number of processes: ");
    scanf("%d", &n);

    if (n < 1 || n > MAX) {
        printf("Invalid number of processes.\n");
        return 1;
    }

    // Read process details and initialize remaining burst time
    for (int i = 0; i < n; i++) {
        p[i].pid = i + 1;
        printf("Enter AT and BT for P%d: ", i + 1);
        scanf("%d%d", &p[i].at, &p[i].bt);

        if (p[i].at < 0 || p[i].bt <= 0) {
            printf("Invalid arrival or burst time.\n");
            return 1;
        }

        p[i].remaining = p[i].bt;
        order[i] = i;
    }

    // Read and validate the time quantum
    printf("Enter time quantum: ");
    scanf("%d", &quantum);

    if (quantum <= 0) {
        printf("Time quantum must be positive.\n");
        return 1;
    }

    // Sort process indices by arrival time
    // Preserve input order when arrival times are equal
    for (int i = 0; i < n - 1; i++) {
        for (int j = 0; j < n - i - 1; j++) {
            if (p[order[j]].at > p[order[j + 1]].at) {
                int t = order[j];
                order[j] = order[j + 1];
                order[j + 1] = t;
            }
        }
    }

    // Initialize circular ready queue capacity
    capacity = n + 1;

    // Continue until all processes have completed
    while (completed < n) {

        // Add all newly arrived processes to the ready queue
        while (next < n && p[order[next]].at <= time) {
            queue[rear] = order[next];
            rear = (rear + 1) % capacity;
            next++;
        }

        // If the queue is empty, move time to the next arrival
        if (front == rear) {
            if (next < n)
                time = p[order[next]].at;
            continue;
        }

        // Remove the first process from the ready queue
        int idx = queue[front];
        front = (front + 1) % capacity;

        // Execute for the smaller of remaining time and quantum
        int run = p[idx].remaining < quantum
                    ? p[idx].remaining : quantum;

        time += run;
        p[idx].remaining -= run;

        // Add processes that arrived during this time slice
        while (next < n && p[order[next]].at <= time) {
            queue[rear] = order[next];
            rear = (rear + 1) % capacity;
            next++;
        }

        // If the process has finished, record its completion time
        if (p[idx].remaining == 0) {
            p[idx].ct = time;

            // Calculate turnaround time and waiting time
            p[idx].tat = p[idx].ct - p[idx].at;
            p[idx].wt = p[idx].tat - p[idx].bt;

            // Update completed process count and total times
            avgWT += p[idx].wt;
            avgTAT += p[idx].tat;
            completed++;
        } else {
            // Place the unfinished process at the end of the queue
            queue[rear] = idx;
            rear = (rear + 1) % capacity;
        }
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
