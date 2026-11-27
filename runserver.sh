#!/bin/bash
# Script based on work by stephenclau
# https://github.com/stephenclau/icarus/blob/main/README.md


function initial_setup () {
  echo "░█▀▀                   ░░░█▀▄                    ░▀"
  echo "░▀▀█░▀▄▀░█░░█░█░██▀░█▀▄░░░█░█░█▀▄░▄▀▄░▄▀░░▄▀▄░▄▀█░░░█▀"
  echo "░▀▀▀░░█░░█▄░▀▄▀░█▄▄░█▀▄░░░▀▀░░█▀▄░█▀█░▀▄█░▀▄▀░█░█░░░▄█"
  echo ""
  echo "██╗   ██╗ █████╗ ██╗    ██╗   ██╗███████╗██╗██╗     ██╗    ███████╗███████╗██████╗ ██╗   ██╗███████╗██████╗"
  echo "██║   ██║██╔══██╗██║    ██║   ██║██╔════╝██║███╗   ███║    ██╔════╝██╔════╝██╔══██╗██║   ██║██╔════╝██╔══██╗"
  echo "██║   ██║███████║██║    ████████║█████╗  ██║███║   ███║    ███████╗█████╗  ██████╔╝██║   ██║█████╗  ██████╔╝"
  echo "╚██╗ ██╔╝██╔══██║██║    ██╔═══██║██╔══╝  ██║██╗█╗ █╝██║    ╚════██║██╔══╝  ██╔══██╗╚██╗ ██╔╝██╔══╝  ██╔══██╗"
  echo " ╚████╔╝ ██╔══██║██████╗██║   ██║███████╗██║██║ ██║ ██║    ███████║███████╗██║  ██║ ╚████╔╝ ███████╗██║  ██║"
  echo "  ╚═══╝  ╚═╝  ╚═╝╚═════╝╚═╝   ╚═╝╚══════╝╚═╝╚═╝ ╚═╝ ╚═╝    ╚══════╝╚══════╝╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝  ╚═╝"
  echo ""
  echo " ██████╗ ██████╗ ███╗   ██╗████████╗ █████╗ ██╗███╗   ██╗███████╗██████╗ ██╗███████╗███████╗██████╗ "
  echo "██╔════╝██╔═══██╗████╗  ██║╚══██╔══╝██╔══██╗██║████╗  ██║██╔════╝██╔══██╗██║╚══███╔╝██╔════╝██╔══██╗"
  echo "██║     ██║   ██║██╔██╗ ██║   ██║   ███████║██║██╔██╗ ██║█████╗  ██████╔╝██║  ███╔╝ █████╗  ██║  ██║"
  echo "██║     ██║   ██║██║╚██╗██║   ██║   ██╔══██║██║██║╚██╗██║██╔══╝  ██╔══██╗██║ ███╔╝  ██╔══╝  ██║  ██║"
  echo "╚██████╗╚██████╔╝██║ ╚████║   ██║   ██║  ██║██║██║ ╚████║███████╗██║  ██║██║███████╗███████╗██████╔╝"
  echo " ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═══╝╚══════╝╚═╝  ╚═╝╚═╝╚══════╝╚══════╝╚═════╝ "
  echo ""
  echo ==============================================================
  echo Server Config
  echo ==============================================================
  export SteamAppId=892970
  export DedicatedServerAppId=896660
  if [ "$ServerPass" = ValheimPass ]; then
    echo "ERROR: Default password detected. You need to change it."
    exit 1
  fi
  echo Server Name     : $ServerName
  echo Game Port       : $ServerPort
  echo World Name      : $WorldName
  echo Public          : $Public
  echo Server Password : $ServerPass
  echo ""
}

function update() {
  echo ==============================================================
  echo Updating SteamCMD...
  echo ==============================================================
  /home/steam/steamcmd/steamcmd.sh +quit

  echo ==============================================================
  echo Updating/downloading game through steam
  echo ==============================================================
  MAX_RETRIES=3
  RETRY_COUNT=0

  while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do

    sleep 1

    /home/steam/steamcmd/steamcmd.sh \
        +force_install_dir /home/steam/valheimserver \
        +login anonymous \
        +app_update $DedicatedServerAppId \
        +quit

      EXIT_CODE=$?
      
      if [ $EXIT_CODE -eq 0 ]; then
          echo "Game update successful"
          date > /home/steam/steamcmd/.last_update
          break
      else
          RETRY_COUNT=$((RETRY_COUNT + 1))
          
          if [ $RETRY_COUNT -lt $MAX_RETRIES ]; then
              echo "Update failed with exit code $EXIT_CODE"
              echo "Cleaning retrying..."
              
              rm -rf /home/steam/valheimserver/steamapps/appmanifest_$DedicatedServerAppId.acf
              
              sleep 1
          fi
      fi
  done

  if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
      echo "ERROR: Failed to update game after $MAX_RETRIES attempts"
      exit 1
  fi
}

function rungame () {
  echo ==============================================================
  echo Starting Server...
  echo ==============================================================
  exec /home/steam/valheimserver/valheim_server.x86_64 \
    -name "$ServerName" \
    -port "$ServerPort" \
    -nographics \
    -batchmode \
    -world "$WorldName" \
    -password "$ServerPass" \
    -public $Public \
    -console \
    -logfile /home/steam/logs/valheim.log
}

#=============================================================
# Main Script Logic
initial_setup
update
rungame
#=============================================================
