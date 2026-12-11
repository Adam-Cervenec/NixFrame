#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

const char *HELP_TEXT = "TODO\n";

typedef enum { COMMAND_HELP, COMMAND_INIT, COMMAND_REBUILD } Command;

bool initHost(const char *hostname);
void rebuildHost(const char *hostname);
static Command parseArguments(int argc, char **argv);
static void executeCommand(Command cmd, const char *hostname);

int main(int argc, char **argv) {
    Command cmd = parseArguments(argc, argv);
    if (cmd == COMMAND_HELP) {
        printf("%s", HELP_TEXT);
        return 0;
    }

    executeCommand(cmd, argv[2]);

    return 0;
}

static Command parseArguments(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "Missing command. Use --help for usage.\n");
        exit(1);
    }

    const char *command = argv[1];

    if (strcmp(command, "--help") == 0) {
        if (argc == 2)
            return COMMAND_HELP;

        fprintf(stderr, "--help takes no arguments.\n");
        exit(1);
    }

    Command parsed;
    if (strcmp(command, "init") == 0) {
        parsed = COMMAND_INIT;
    } else if (strcmp(command, "rebuild") == 0) {
        parsed = COMMAND_REBUILD;
    } else {
        fprintf(stderr, "Unknown command: %s\n", command);
        exit(1);
    }

    if (argc != 3) {
        fprintf(stderr, "Usage: nixframe-installer %s <HOSTNAME>\n", command);
        exit(1);
    }

    return parsed;
}

static void executeCommand(Command cmd, const char *hostname) {
    switch (cmd) {
    case COMMAND_INIT:
        initHost(hostname);
        break;
    case COMMAND_REBUILD:
        rebuildHost(hostname);
        break;
    default:
        break;
    }
}
bool initHost(const char *hostname) {
    printf("Init host %s\n", hostname);
    if ((strcmp(hostname, "")) == 0) {
        fprintf(stderr, "Invalid hostname");
        exit(1);
    }
    if(hostname[0] == '-')
    for (size_t i = 0; i < strlen(hostname); i++) {
        if (hostname[i] < 'A' || hostname[i] > 'Z' || hostname[i] < 'a' ||
              hostname[i] > 'z' || hostname[i] != '-') {
            fprintf(stderr, "Invalid hostname");
            exit(1);
        }
    }
    return true;
}
void rebuildHost(const char *hostname) {
    printf("Rebuild host %s\n", hostname);
}
