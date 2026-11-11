# 1. Image de base officielle OSRF avec ROS 2 Jazzy + Gazebo + RViz2
FROM osrf/ros:jazzy-desktop-full

# 2. Nom d'utilisateur souhaité
ARG USERNAME=sidibe

# 3. Renommer l'utilisateur 'ubuntu' par défaut en 'sidibe'
#    (évite le conflit GID 1000 déjà utilisé par ubuntu)
RUN usermod -l $USERNAME ubuntu && \
    groupmod -n $USERNAME ubuntu && \
    usermod -d /home/$USERNAME -m $USERNAME && \
    apt-get update && \
    apt-get install -y sudo && \
    echo "$USERNAME ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/$USERNAME && \
    chmod 0440 /etc/sudoers.d/$USERNAME

# 4. Installation des paquets ROS 2 supplémentaires nécessaires
RUN apt-get update && apt-get install -y \
    ros-jazzy-xacro \
    ros-jazzy-joint-state-publisher-gui \
    ros-jazzy-robot-state-publisher \
    ros-jazzy-turtlebot3-gazebo \
    ros-jazzy-ros2-control \
    ros-jazzy-ros2-controllers \
    ros-jazzy-gz-ros2-control \
    ros-jazzy-ros-gz \
    && rm -rf /var/lib/apt/lists/*

# 5. Ajouter le sourcing ROS 2 au .bashrc de l'utilisateur
RUN echo "source /opt/ros/jazzy/setup.bash" >> /home/$USERNAME/.bashrc

# 6. Passer à l'utilisateur non-root et définir le dossier de travail
USER $USERNAME
WORKDIR /home/$USERNAME/ros2_ws

CMD ["bash"]