--!strict
-- Balancing-Werte an EINER Stelle. Achtung: wird zum Client repliziert, also
-- nichts Geheimes. Der Server prüft trotzdem alles selbst.
--
-- Startwerte aus der Simulation (siehe PLAN.md, Abschnitt 4): erste Käufe alle
-- 20–40 s, später 2–4 min, alle 16 Starter-Teile in ~24 min.

return table.freeze({
	STARTING_CASH = 30,

	-- Preis eines Teils = PRICE_BASE × PRICE_GROWTH ^ order
	PRICE_BASE = 10,
	PRICE_GROWTH = 1.75,

	-- Produktion
	TICK_SECONDS = 1,
	-- Die Kasse fasst so viele Sekunden Einkommen, danach steht "Kasse voll"
	COLLECTOR_CAP_SECONDS = 600,
	COLLECTOR_MIN_CAPACITY = 100,

	-- Schutz gegen Touch-Spam
	COLLECT_COOLDOWN = 0.5,
	PURCHASE_DEBOUNCE = 0.5,

	-- Inseln
	PLOT_COUNT = 6,
	PLOT_RING_RADIUS = 170,
	PLOT_HEIGHT = 60,
	PLOT_SIZE = Vector3.new(96, 4, 96),
})
