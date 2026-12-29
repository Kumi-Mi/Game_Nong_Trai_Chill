extends Panel
const Session := preload("res://farm_session.gd")
const Trader := Session.Trader
signal ordered(key: String, amount: int)
var _session: Session
var _row := 0
var _amount := 1

func _ready() -> void:
	$Row0.pressed.connect(_select.bind(0))
	$Row1.pressed.connect(_select.bind(1))
	$Minus.pressed.connect(_step.bind(-1))
	$Plus.pressed.connect(_step.bind(1))
	$Buy.pressed.connect(func() -> void: ordered.emit(_key(),_amount))

func open(session: Session) -> void:
	_session = session
	_select(0)

func _key() -> String:
	return _session.trader.stock.keys()[_row]

func _select(index: int) -> void:
	_row = index
	_amount = 1
	refresh()

func _step(delta: int) -> void:
	_amount += delta
	refresh()

func refresh() -> void:
	var trader := _session.trader
	var key := _key()
	var count: int = trader.stock[key]
	_amount = clampi(_amount,1,maxi(1,count))
	var total: int = Trader.PRICE[key] * _amount
	$Wallet.text = "%d xu" % _session.coins
	for i in 2:
		var item: String = trader.stock.keys()[i]
		get_node("Row%d" % i).text = "%s%s   ·   %d xu   ·   Còn %d" % ["◆  " if i == _row else "", Trader.NAMES[item],Trader.PRICE[item],trader.stock[item]]
	$Detail.text = Trader.USE[key]
	$Amount.text = str(_amount) if count else "0"
	$Minus.disabled = _amount <= 1
	$Plus.disabled = _amount >= count
	$Buy.disabled = count == 0 or total > _session.coins
	$Buy.text = ("Mua  ·  %d xu" % total if total <= _session.coins else "Thiếu %d xu" % (total-_session.coins)) if count else "Đã bán hết"
	$Next.text = "Ghé lại ngày %d/%d   ·   Phân trong túi × %d" % [Session.Calendar.day_of_month(trader.next_day),Session.Calendar.month(trader.next_day),trader.compost]
