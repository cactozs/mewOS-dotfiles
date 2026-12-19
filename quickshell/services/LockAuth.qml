pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Pam
import QtQuick

// PAM state shared by every lock surface. No IPC unlock by design.
Singleton {
    id: root

    signal unlocked()

    property string password: ""
    property bool busy: false
    property string error: ""
    property bool locked: false

    onPasswordChanged: {
        if (!root.busy)
            root.error = "";
    }

    function tryUnlock(): void {
        if (root.busy || root.password.length === 0)
            return;
        root.busy = true;
        root.error = "";
        if (!pam.start()) {
            root.busy = false;
            root.error = "ошибка аутентификации";
        }
    }

    function reset(): void {
        root.password = "";
        root.error = "";
        root.busy = false;
    }

    PamContext {
        id: pam

        config: "login"

        onPamMessage: {
            if (this.responseRequired)
                this.respond(root.password);
        }

        onCompleted: result => {
            root.busy = false;
            if (result === PamResult.Success) {
                root.unlocked();
                root.reset();
                return;
            }
            root.password = "";
            if (result === PamResult.MaxTries)
                root.error = "слишком много попыток";
            else if (result === PamResult.Failed)
                root.error = "неверный пароль";
            else
                root.error = "ошибка аутентификации";
        }

        onError: {
            root.busy = false;
            root.password = "";
            root.error = "ошибка аутентификации";
        }
    }
}
