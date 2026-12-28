import time
import requests
import pandas as pd

HEADERS = {"User-Agent": "IndianFashionDemandPortfolio/1.0 (https://github.com/shabinpk)"}

# (Display Name, Wikipedia Article, Segment, Market Scope)
ENTITIES = [
    ("Max Fashion", "Max_Fashion", "Value Fashion", "Indian"),
    ("Louis Philippe", "Louis_Philippe_(brand)", "Formal & Smart-Casual", "Indian"),
    ("Peter England", "Peter_England", "Formal & Smart-Casual", "Indian"),
    ("Fabindia", "Fabindia", "Ethnic & Lifestyle", "Indian"),
    ("Zara", "Zara_(retailer)", "Fast Fashion", "Global (India Presence)"),
    ("H&M", "H%26M", "Fast Fashion", "Global (India Presence)"),
]

ACCESS_TYPES = ["desktop", "mobile-web", "mobile-app"]
START_DATE = "20250101"
END_DATE = "20261222"

rows = []
for name, article, segment, scope in ENTITIES:
    for access in ACCESS_TYPES:
        url = (
            f"https://wikimedia.org/api/rest_v1/metrics/pageviews/per-article/"
            f"en.wikipedia/{access}/user/{article}/daily/{START_DATE}/{END_DATE}"
        )
        r = requests.get(url, headers=HEADERS, timeout=15)
        if r.status_code == 200:
            for item in r.json().get("items", []):
                rows.append({
                    "brand_name": name,
                    "article_title": article,
                    "segment": segment,
                    "market_scope": scope,
                    "access_type": access,
                    "view_date": f"{item['timestamp'][:4]}-{item['timestamp'][4:6]}-{item['timestamp'][6:8]}",
                    "views": item["views"],
                })
        else:
            print(f"Skipped {name} ({access}) - HTTP {r.status_code}")
        time.sleep(0.1)
    print(f"Done: {name}")

df = pd.DataFrame(rows)
df.to_csv("wiki_indian_fashion_raw.csv", index=False)
print(f"\nSaved {len(df)} rows to wiki_fashion_pageviews.csv")