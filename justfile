default_host := `hostname`

switch host=default_host:
  nh os switch '.#{{host}}'

gc:
  nh clean
