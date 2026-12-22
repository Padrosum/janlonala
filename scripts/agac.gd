class_name Agac
extends RefCounted
## Yasak Ağaç: ruhla büyüyen kalıcı gelişim. Dört dal; her düğüm altındakini ister.
## dugum: {ad, st (rütbe başına), en (azami rütbe), ucret}

const DAL := [
	{ad = "MICHAEL", alt = "Soldier", renk = "d1503f", dugum = [
		{ad = "Sword Hand", st = {hasar = 0.05}, en = 5, ucret = 50},
		{ad = "Unshakable", st = {denge = 0.10}, en = 3, ucret = 90},
		{ad = "Wrath", st = {hinc = 0.15}, en = 3, ucret = 140},
		{ad = "Heavenly Armor", st = {zirh = 0.04}, en = 3, ucret = 220},
		{ad = "Judgment", st = {infaz = 0.5, hasar = 0.08}, en = 1, ucret = 700}]},
	{ad = "RAPHAEL", alt = "Healer", renk = "77b05a", dugum = [
		{ad = "Vitality", st = {can = 10}, en = 5, ucret = 50},
		{ad = "Deep Flask", st = {testi_g = 0.10}, en = 3, ucret = 90},
		{ad = "Joy of Living", st = {calma = 2}, en = 3, ucret = 140},
		{ad = "One More Sip", st = {testi = 1}, en = 2, ucret = 300},
		{ad = "Protector", st = {diril = 1}, en = 1, ucret = 900}]},
	{ad = "SEMYAZA", alt = "Watcher", renk = "9a97a3", dugum = [
		{ad = "Breath", st = {dayan = 8}, en = 5, ucret = 50},
		{ad = "Wind", st = {yenile = 0.10}, en = 3, ucret = 90},
		{ad = "Keen Eye", st = {kritik = 0.04}, en = 3, ucret = 140},
		{ad = "Wing Trace", st = {yuvarlan = 0.10, hiz = 0.03}, en = 3, ucret = 220},
		{ad = "Ambush", st = {pusu = 1, kritik_g = 0.25}, en = 1, ucret = 700}]},
	{ad = "AZAZEL", alt = "Sorcerer", renk = "6a8fe0", dugum = [
		{ad = "Corrupting Word", st = {buyu = 0.10}, en = 5, ucret = 50},
		{ad = "Hungry Soul", st = {ruh = 0.08}, en = 3, ucret = 90},
		{ad = "Alchemist", st = {bulma = 0.20}, en = 3, ucret = 140},
		{ad = "Short Rite", st = {bekleme = 0.10}, en = 3, ucret = 220},
		{ad = "Third Talisman", st = {}, en = 1, ucret = 800, yuva = true}]},
]

static func kimlik(d: int, i: int) -> String: return "%d.%d" % [d, i]

static func bedel(d: int, i: int, rutbe: int) -> int:
	return int(DAL[d].dugum[i].ucret * (1.0 + 0.55 * rutbe))

static func acik(sahip: Dictionary, d: int, i: int) -> bool:
	return i == 0 or int(sahip.get(kimlik(d, i - 1), 0)) >= (2 if i == 1 else 1)

static func harcanan(sahip: Dictionary) -> int:
	var t := 0
	for d in DAL.size():
		for i in DAL[d].dugum.size():
			for r in int(sahip.get(kimlik(d, i), 0)): t += bedel(d, i, r)
	return t
