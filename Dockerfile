# Utiliser l'image de base Ubuntu
FROM ubuntu:22.04

# Exposer les ports nécessaires : 80 pour NoVNC et 5901 pour VNC
EXPOSE 80
EXPOSE 5901

# Définir la résolution de l'écran par défaut (modifiable via ENV RESOLUTION)
ENV RESOLUTION=1920x1080

# Mettre à jour et installer les paquets nécessaires
RUN apt-get update && \
    apt-get install -y \
    qemu-kvm \
    qemu-system-x86 \
    novnc \
    x11vnc \
    openbox \
    firefox \
    neofetch \
    kitty \
    supervisor \
    dbus-x11 \
    xorg \
    && apt-get clean

# Créer un utilisateur non-root (vncuser) et configurer son mot de passe
RUN useradd -m -s /bin/bash vncuser && \
    echo "vncuser:vncpassword" | chpasswd

# Créer un script pour démarrer la VM, Xvfb, Openbox et NoVNC
RUN echo "#!/bin/bash\n\
    export DISPLAY=:1\n\
    # Démarrer Xvfb (serveur X virtuel)\n\
    Xvfb :1 -screen 0 $RESOLUTION -ac &\n\
    sleep 2\n\
    # Démarrer Openbox (gestionnaire de fenêtres léger)\n\
    openbox &\n\
    # Démarrer QEMU avec KVM\n\
    qemu-system-x86_64 -enable-kvm -m 2G -vnc :1 -cdrom /path/to/iso/image.iso -boot d &\n\
    # Démarrer NoVNC\n\
    /usr/bin/novnc --vnc localhost:5901 --listen 80" > /start.sh && \
    chmod +x /start.sh

# Exécuter le script de démarrage
CMD ["/start.sh"]
