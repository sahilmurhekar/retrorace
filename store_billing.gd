class_name StoreBilling
extends Node

signal packs_updated(prices: Dictionary, note: String)
signal purchased(retros: int)

# Create these exact product IDs in Google Play Console as one-time products.
const PACKS := [
	["retros_small", 5000, "Pocket Change"],
	["retros_medium", 15000, "Glovebox Stash"],
	["retros_large", 40000, "Trunk Load"],
	["retros_huge", 100000, "Armoured Van"],
	["retros_vault", 250000, "The Vault"],
]

const OK_CODE := 0      # BillingResponseCode.OK
const PURCHASED := 1    # PurchaseState.PURCHASED

var save: SaveStore
var client: Object
var product_type := 0
var prices := {}
var testing := false

func setup(store: SaveStore) -> void:
	save = store
	# found by name, so the game still compiles without the plugin
	if OS.get_name() == "Android":
		for entry: Dictionary in ProjectSettings.get_global_class_list():
			if entry["class"] == &"BillingClient":
				var script: GDScript = load(entry["path"])
				client = script.new()
				var constants := script.get_script_constant_map()
				if constants.has("ProductType"):
					product_type = constants["ProductType"]["INAPP"]
	if client == null:
		testing = OS.has_feature("editor")
		if testing:
			for pack: Array in PACKS:
				prices[pack[0]] = "FREE TEST"
		packs_updated.emit(prices, "Editor test mode: no money is charged." if testing else "Purchases are not available on this device.")
		return
	if client is Node:
		add_child(client as Node)
	client.connect("connected", _on_connected)
	client.connect("disconnected", _on_disconnected)
	client.connect("connect_error", _on_connect_error)
	client.connect("query_product_details_response", _on_products)
	client.connect("query_purchases_response", _on_purchases)
	client.connect("on_purchase_updated", _on_purchases)
	packs_updated.emit(prices, "Connecting to Google Play...")
	client.call("start_connection")

func _on_connected() -> void:
	var ids := PackedStringArray()
	for pack: Array in PACKS:
		ids.append(pack[0])
	client.call("query_product_details", ids, product_type)
	# finishes anything paid for while the game was closed
	client.call("query_purchases", product_type)

func _on_disconnected() -> void:
	packs_updated.emit({}, "Google Play disconnected. Reopen the game to try again.")

func _on_connect_error(_code: int, _reason: String) -> void:
	packs_updated.emit({}, "Could not reach Google Play. Check your connection.")

# the price sits inside nested offer details, so search for it
func _find_price(value: Variant) -> String:
	if value is Dictionary:
		if value.has("formatted_price"):
			return str(value["formatted_price"])
		for key: Variant in value:
			var inside := _find_price(value[key])
			if inside != "":
				return inside
	elif value is Array:
		for item: Variant in value:
			var inside := _find_price(item)
			if inside != "":
				return inside
	return ""

func _on_products(result: Dictionary) -> void:
	if int(result.get("response_code", -1)) != OK_CODE:
		packs_updated.emit({}, "Prices could not be loaded.")
		return
	for product: Dictionary in result.get("product_details", []):
		var price := _find_price(product)
		if price != "":
			prices[str(product.get("product_id", ""))] = price
	packs_updated.emit(prices, "Retros packs are optional. Every car can be earned by driving.")

func buy(id: String) -> void:
	if testing:
		_add(id)
	elif client and prices.has(id):
		client.call("purchase", id)

func _add(id: String) -> void:
	for pack: Array in PACKS:
		if pack[0] == id:
			var amount: int = pack[1]
			save.coins += amount
			save.write()
			purchased.emit(amount)

func _on_purchases(result: Dictionary) -> void:
	if int(result.get("response_code", -1)) != OK_CODE:
		return   # cancelled or failed: nothing was bought
	for purchase: Dictionary in result.get("purchases", []):
		if int(purchase.get("purchase_state", 0)) != PURCHASED:
			packs_updated.emit(prices, "Payment pending. Retros arrive once it clears.")
			continue
		var token := str(purchase.get("purchase_token", ""))
		if token == "":
			continue
		# the token is saved with the Retros, so a purchase is never paid out twice
		if token not in save.tokens:
			save.tokens.append(token)
			if save.tokens.size() > 50:
				save.tokens = save.tokens.slice(-50)
			for id: Variant in purchase.get("product_ids", []):
				_add(str(id))
		client.call("consume_purchase", token)
