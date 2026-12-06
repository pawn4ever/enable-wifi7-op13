#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
done
sleep 5
cmd wifi force-country-code enabled US
