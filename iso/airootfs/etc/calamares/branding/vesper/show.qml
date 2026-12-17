import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation
{
    id: presentation

    Timer {
        interval: 8000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: presentation.goToNextSlide()
    }

    Slide {
        Rectangle { anchors.fill: parent; color: "#1a1b26" }
        Image {
            id: logo
            source: "logo.png"
            width: 160; height: 160
            fillMode: Image.PreserveAspectFit
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -60
        }
        Text {
            anchors.horizontalCenter: logo.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: 24
            color: "#c0caf5"
            font.pixelSize: 18
            text: "Installing Vesper Linux.<br/>Packages come from the [core] repository on this medium."
            horizontalAlignment: Text.Center
        }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#1a1b26" }
        Text {
            anchors.centerIn: parent
            color: "#c0caf5"
            font.pixelSize: 18
            horizontalAlignment: Text.Center
            text: "After rebooting, manage software with <b>pacman</b>:<br/><br/>" +
                  "<tt>pacman -Syu</tt> &nbsp; update<br/><tt>pacman -S nix</tt> &nbsp; add the Nix package manager<br/>" +
                  "<tt>pacman -S vesper-desktop</tt> &nbsp; the Hyprland desktop"
        }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#1a1b26" }
        Text {
            anchors.centerIn: parent
            color: "#c0caf5"
            font.pixelSize: 18
            horizontalAlignment: Text.Center
            text: "Services are managed with <b>svc</b>:<br/><br/><tt>svc list</tt><br/><tt>svc enable nix-daemon</tt>"
        }
    }

    function onActivate() { presentation.currentSlide = 0; }
    function onLeave() { }
}
