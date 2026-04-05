import telebot
import requests

# Замени на свой токен от BotFather
BOT_TOKEN = '8463547714:AAFFpWQ-0q0vnG0S1-b_jPznQhZgvgr_-jw

bot = telebot.TeleBot(BOT_TOKEN)

def get_weather(city):
    geo_url = f"https://geocoding-api.open-meteo.com/v1/search?name={city}&count=1&language=ru&format=json"
    geo_res = requests.get(geo_url).json()
    if not geo_res.get("results"): return None
    data = geo_res["results"][0]
    weather_url = f"https://api.open-meteo.com/v1/forecast?latitude={data['latitude']}&longitude={data['longitude']}&current=temperature_2m,rain,showers,snowfall"
    res = requests.get(weather_url).json()
    return {"temp": res["current"]["temperature_2m"], "is_rain": res["current"]["rain"] > 0, "city": data["name"]}

@bot.message_handler(content_types=['text'])
def check(m):
    w = get_weather(m.text)
    if not w:
        bot.send_message(m.chat.id, "Город не найден")
        return
    t = w["temp"]
    res = []
    if t > 28: res.append("☀️ Жара!")
    if t < 5: res.append("🥶 Холодрыга!")
    if w["is_rain"]: res.append("🌧️ Дождь!")
    msg = f"📍 {w['city']}: {t}°C\n\n" + ("🚨 НЕ ВЫХОДИ:\n" + "\n".join(res) if res else "✅ Погода норм!")
    bot.send_message(m.chat.id, msg)

bot.polling()
