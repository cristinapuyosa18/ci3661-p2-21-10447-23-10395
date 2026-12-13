% Catálogo
mostro(mega_knight,      7, oscuridad, 3000).
mostro(electro_wizard,   4, luz,       1200).
mostro(sparky,           6, luz,       3000).
mostro(mighty_miner,     4, tierra,    2200).
mostro(minions,          3, viento,    1200).
mostro(elixir_collector, 6, tierra,    0).

conjuro(mirror).
conjuro(arrows).

% Mazo
en_mazo(electro_wizard, 2).
en_mazo(sparky, 2).
en_mazo(mighty_miner, 2).
en_mazo(minions, 3).
en_mazo(elixir_collector, 2).
en_mazo(mirror, 2).
en_mazo(arrows, 3).

% Mano
en_mano(mega_knight).
en_mano(minions).
en_mano(mighty_miner).