# -*- mode: sh -*-
# Sailjail profile for Waves, after the stock sailfish-browser.profile.
dbus-user.own fyi.pip.waves.ui
# Each web app from the app grid runs as its own instance, started by the
# launcher service when the browser opens the app's link.
dbus-user.own fyi.pip.waves.webapp.*
dbus-user.own fyi.pip.waves.webapps
dbus-user.call com.jolla.settings=com.jolla.settings.ui.showTransfers@/com/jolla/settings/ui
# Web apps added to the app grid are packages of their own: ask the system to
# install them and hear how it went.
dbus-user.talk org.sailfishos.installationhandler
dbus-user.broadcast org.sailfishos.installationhandler=org.sailfishos.installationhandler.*@/*

dbus-system.talk org.nemomobile.devicelock
dbus-system.call org.nemomobile.devicelock=org.nemomobile.devicelock.Authenticator.*@/authenticator

# The engine clears its startup cache when the package touches this file.
whitelist /var/lib/_WAVES_CACHE_CLEAN_

# Saving bookmarks to the launcher.
# Override read-only from whitelist-common.inc
read-write ${HOME}/.local/share/applications
# Stop Base.permission from making the dir read-only
ignore read-only ${HOME}/.local/share/applications

include /etc/sailjail/permissions/sailfish-policy.inc
