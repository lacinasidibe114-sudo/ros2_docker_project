<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&height=210&color=0:070A10,55:0B2A33,100:0FB5A0&text=ROS%202%20Docker&fontColor=E8F3F1&fontSize=46&fontAlignY=36&desc=ROS%202%20Jazzy%20%C2%B7%20Gazebo%20Harmonic%20%C2%B7%20GPU&descAlignY=57&descSize=17&animation=fadeIn" alt="ROS 2 Docker : ROS 2 Jazzy · Gazebo Harmonic · GPU" width="100%" />

<p>
  <img src="https://img.shields.io/badge/ROS%202-Jazzy-22314E?style=flat-square&logo=ros&logoColor=white" alt="ROS 2 Jazzy" />
  <img src="https://img.shields.io/badge/Docker-compose-2496ED?style=flat-square&logo=docker&logoColor=white" alt="Docker compose" />
  <img src="https://img.shields.io/badge/Gazebo-Harmonic-F58113?style=flat-square" alt="Gazebo Harmonic" />
</p>

<p><b><a href="https://lacinasidibe114-sudo.github.io/lacina-portfolio/">Portfolio</a> · <a href="https://github.com/lacinasidibe114-sudo">Tous mes projets</a></b></p>

</div>

## En bref

Un environnement de développement **ROS 2 Jazzy + Gazebo Harmonic entièrement conteneurisé**, prêt à lancer des simulations graphiques (Gazebo, RViz) avec accélération GPU depuis Docker.

Le but : obtenir un environnement **reproductible** sur n'importe quelle machine Ubuntu, sans installer ROS 2 sur l'hôte, tout en gardant le code source modifiable depuis l'éditeur de l'hôte grâce à un volume monté.

Le workspace embarqué reprend ma stack de cartographie et localisation ([`Tuto`](https://github.com/lacinasidibe114-sudo/Tuto)) portée de Humble vers Jazzy.

## Ce que fournit l'image

| Élément | Détail |
|---|---|
| Image de base | `osrf/ros:jazzy-desktop-full` (ROS 2, Gazebo, RViz 2) |
| Packages ajoutés | `ros2_control`, `ros2_controllers`, `gz_ros2_control`, `ros_gz`, `xacro`, `turtlebot3_gazebo`, outils `robot_state_publisher` |
| Utilisateur | `sidibe` non-root avec `sudo` (UID 1000, l'utilisateur `ubuntu` de l'image renommé) : les fichiers créés dans le volume restent modifiables sur l'hôte |
| GPU | Accès à `/dev/dri` + groupe `video` pour le rendu matériel |
| Affichage | Partage X11 (`DISPLAY`, `.Xauthority`) pour Gazebo et RViz |
| Réseau | `network_mode: host` : les topics ROS 2 sont visibles depuis l'hôte (`ROS_DOMAIN_ID=0`) |

## Architecture

```mermaid
flowchart LR
    subgraph HOTE["Machine hôte (Ubuntu)"]
        SRC["~/ros2_docker_project/ros2_ws<br/>code source"]
        X11["Serveur X11"]
        GPU["GPU /dev/dri"]
    end
    subgraph CONT["Conteneur ros2_dev_gazebo"]
        ROS["ROS 2 Jazzy"] --- GZ["Gazebo Harmonic"]
        ROS --- RVIZ["RViz 2"]
        WS["/home/sidibe/ros2_ws"]
    end
    SRC <-->|volume| WS
    X11 <-->|/tmp/.X11-unix| GZ
    GPU --> GZ
```

## Démarrage rapide

```bash
git clone https://github.com/lacinasidibe114-sudo/ros2_docker_project.git ~/ros2_docker_project
cd ~/ros2_docker_project

xhost +local:docker            # autoriser l'affichage depuis le conteneur
docker compose build
docker compose run --rm ros2

# Dans le conteneur
colcon build && source install/setup.bash
ros2 launch robot_description gazebo_complet.launch.py
ros2 launch robot_mapping slam_toolbox.launch.py
```

> Si Gazebo ou RViz plantent au démarrage, décommentez `LIBGL_ALWAYS_SOFTWARE=1` dans `docker-compose.yml` pour basculer sur le rendu logiciel.

## Workspace inclus

| Package | Rôle |
|---|---|
| `robot_description` | Robot différentiel, LiDAR 2D/3D, mondes Gazebo |
| `controller` | `diff_drive_controller` |
| `robot_mapping` | `slam_toolbox`, Cartographer 2D, RTAB-Map |
| `robot_localisation` | AMCL et localisation RTAB-Map |

---

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&section=footer&height=110&color=0:0FB5A0,45:0B2A33,100:070A10" width="100%" alt="" />

<sub><b>Lacina Sidibé</b> · Élève-ingénieur Robotique &amp; IA · <a href="https://lacinasidibe114-sudo.github.io/lacina-portfolio/">Portfolio</a> · en recherche de PFE 2027</sub>

</div>
