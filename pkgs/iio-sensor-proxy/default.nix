{ iio-sensor-proxy }:
iio-sensor-proxy.overrideAttrs (prev: {
  patches = (prev.patches or [ ]) ++ [ ./race-condition-fix.patch ];
})
