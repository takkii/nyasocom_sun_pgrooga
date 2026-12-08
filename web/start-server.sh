#!/bin/sh
echo "run start-server.sh" &

rails s --environment=production

# rails server -p 3000 -b 0.0.0.0
