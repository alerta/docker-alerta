#!/bin/bash

RUN_ONCE=/app/.run_once

# Generate server config, if not supplied
if [ ! -f "${ALERTA_SVR_CONF_FILE}" ]; then
  cat >"${ALERTA_SVR_CONF_FILE}" << EOF
SECRET_KEY = '$(< /dev/urandom tr -dc A-Za-z0-9_\!\@\#\$\%\^\&\*\(\)-+= | head -c 32)'
EOF
fi

if [ ! -f "${RUN_ONCE}" ]; then

  BASE_PATH=$(echo "/"${BASE_URL#*//*/} | tr -s /)
  sed -i 's@!BASE_PATH!@'"$BASE_PATH"'@' /app/uwsgi.ini
  
  # Init admin users and API keys
  if [ -n "${ADMIN_USERS}" ]; then
    if [ -n "${ADMIN_PASSWORD}" ]; then
      alertad user --password "${ADMIN_PASSWORD}" --all
    else
      echo "ADMIN_PASSWORD is not set; skipping creation of admin users." >&2
    fi
    alertad key --all >/dev/null

    # Create user-defined API key, if required
    if [ -n "${ADMIN_KEY}" ]; then
      alertad key --username $(echo ${ADMIN_USERS} | cut -d, -f1)  --key "${ADMIN_KEY}" >/dev/null
    fi
  fi

  # Install plugins
  IFS=","
  for plugin in ${INSTALL_PLUGINS}
  do
    echo "Installing plugin '${plugin}'"
    /venv/bin/pip install git+https://github.com/alerta/alerta-contrib.git#subdirectory=plugins/$plugin
  done
  touch ${RUN_ONCE}
fi

# Generate client config, if not supplied
if [ ! -f "${ALERTA_CONF_FILE}" ]; then
  API_KEY=${ADMIN_KEY:-$(alertad keys 2>/dev/null | head -1 | cut -d" " -f1)}
  if [ -n "${API_KEY}" ]; then
    cat >${ALERTA_CONF_FILE} << EOF
[DEFAULT]
endpoint = http://localhost:8080${BASE_PATH}
key = ${API_KEY}
EOF
  else
    cat >${ALERTA_CONF_FILE} << EOF
[DEFAULT]
endpoint = http://localhost:8080${BASE_PATH}
EOF
  fi
fi

exec "$@"
