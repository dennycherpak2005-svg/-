--!strict
-- Kleines Signal für Ereignisse zwischen Modulen (z. B. Purchases.ItemPurchased),
-- damit Systeme nicht gegenseitig in ihre Interna greifen.

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, handler: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, handler: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	DisconnectAll: (self: Signal<T...>) -> (),
}

local Signal = {}

function Signal.new<T...>(): Signal<T...>
	local handlers: { [Connection]: (T...) -> () } = {}
	local signal = {} :: Signal<T...>

	local function connect(_: Signal<T...>, handler: (T...) -> ()): Connection
		local connection: Connection
		connection = {
			Connected = true,
			Disconnect = function(_: Connection)
				if connection.Connected then
					connection.Connected = false
					handlers[connection] = nil
				end
			end,
		}
		handlers[connection] = handler
		return connection
	end

	signal.Connect = connect

	signal.Once = function(target: Signal<T...>, handler: (T...) -> ()): Connection
		local connection: Connection
		connection = connect(target, function(...: T...)
			connection:Disconnect()
			handler(...)
		end)
		return connection
	end

	signal.Fire = function(_: Signal<T...>, ...: T...)
		-- Kopie, damit sich Handler während Fire sicher trennen können
		for connection, handler in table.clone(handlers) do
			if connection.Connected then
				task.spawn(handler, ...)
			end
		end
	end

	signal.DisconnectAll = function(_: Signal<T...>)
		for connection in handlers do
			connection.Connected = false
		end
		table.clear(handlers)
	end

	return signal
end

return table.freeze(Signal)
