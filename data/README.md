# Data files

Settings of the models and controllers, the projects (`*.yml`), the 3D model of the kite and two flight logs.

The flight logs `transition.arrow2` and `failure_low_right.arrow2` are old: their columns `azimuth`, `heading` and
`course` all have the opposite sign of a log written with KiteUtils 0.15. Used together, the three columns are the
mirror image of the flight. Negate all three to get the real flight, never only one or two of them.
