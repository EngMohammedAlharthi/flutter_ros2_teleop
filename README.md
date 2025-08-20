# ===============================
# Install ROS2 Packages (Jazzy)
# ===============================
sudo apt update
sudo apt install ros-jazzy-rosbridge-server ros-jazzy-turtlesim -y

# ===============================
# Install Flutter (Linux Desktop)
# ===============================
sudo apt install curl git unzip xz-utils zip clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev build-essential -y

cd ~
curl -O https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.22.2-stable.tar.xz
tar xf flutter_linux_3.22.2-stable.tar.xz
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
flutter doctor

# ===============================
# Create Flutter Project
# ===============================
flutter create ros_teleop
cd ros_teleop

# Add WebSocket dependency
# (edit pubspec.yaml manually and add "web_socket_channel: ^2.4.0" under dependencies)
flutter pub get

# Replace lib/main.dart with your Flutter teleop code (manual step)

# ===============================
# Running the System
# ===============================

# Terminal 1: run rosbridge
source /opt/ros/jazzy/setup.bash
ros2 launch rosbridge_server rosbridge_websocket_launch.xml

# Terminal 2: run turtlesim
source /opt/ros/jazzy/setup.bash
ros2 run turtlesim turtlesim_node

# Terminal 3: run Flutter app
cd ~/ros_teleop
flutter run -d linux

# ===============================
# Restart Instructions (after reboot)
# ===============================
# Just repeat the 3 terminal commands above:
#   1) rosbridge
#   2) turtlesim
#   3) flutter run
