// everyscreen-x2go: X2Go KDrive sessions in EveryScreen.

#include "everyscreen/plugin.h"
#include "x2go/session.h"

int main() {
    everyscreen::Info info{"X2GO", "X2Go", X2GO_PLUGIN_VERSION, {"password", "clipboard", "cursor", "resize"}, 1, 1};
    return everyscreen::run(info, x2go::start_session);
}
