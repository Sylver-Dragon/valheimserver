# This docker container will run a dedicated Valheim game server.
# Use at YOUR OWN RISK!
# This container image was created because I thought it might be fun.  It's probably broken and may cause all kinds of problems, not limited to crashing, loss of data, cancer and your children hating you. I take no responsibility for anything which goes wrong while using this container.

# Build with:
# docker build -t sylver-dragon/valheimserver:latest .

# Reference:
#   https://valheim.com/support/a-guide-to-dedicated-servers/

# Dedicated steamcmd docker image from valve:  
# https://developer.valvesoftware.com/wiki/SteamCMD#Docker
FROM cm2network/steamcmd:latest

ARG SteamAppId=896660

USER root

RUN apt-get update && \
    apt-get install -y libatomic1 libpulse-dev libpulse0 libc6

USER steam

WORKDIR /home/steam/steamcmd

# Required ports.  Make sure to enabled these when running the container.
EXPOSE 2456/udp
EXPOSE 2457/udp
EXPOSE 2458/udp

# Required server information.
# ServerName - (Required) Public server name, may contain spaces may NOT contain special characters
ENV ServerName="Valheim Server" 
# ServerPort - Main server port. Valheim uses the next two ports as well.
ENV ServerPort="2456"
# WorldName - (Required) Name for the game world.  Must be more than 4 characters, may not contain spaces or special characters.
ENV WorldName="Valheim"
# ServerPass - (Required) Password for users accessing the server. May contain spaces.
ENV ServerPass="ValheimPass"
# Public option - (Required) Set server public
ENV Public=0

# fix error Config file not found
RUN rm -rf ~/home/steam/.local/share/Steam/appcache

USER root

COPY runserver.sh /home/steam/runserver.sh
RUN chown steam:steam /home/steam/runserver.sh & \
    chmod +x /home/steam/runserver.sh

USER steam 

# Run start script
CMD /home/steam/runserver.sh
