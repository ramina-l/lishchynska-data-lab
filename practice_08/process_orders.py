from pathlib import Path
import json

data_dir = Path("incoming")
report_path = Path("output") / "daily_report.json"
processed_dir = Path("processed")

# повертає підсумок одного дня
def summarize_file(path: Path) -> dict:
    orders_cnt = 0
    total_amount = 0
    with path.open("r", encoding="utf-8") as f:
        for line in f:
            order = json.loads(line)
            amount = order.get("total_amount") 
            if amount is None:
                continue
            orders_cnt += 1
            total_amount += float(amount)
    return {"orders_cnt": orders_cnt, "total_amount": total_amount}

#записує звіт у JSON
def save_report(report, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=2)

#читає наявний звіт або повертає порожній словник, якщо звіту ще немає
def load_report(path):
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)

#переміщує оброблений файл у папку processed
def move_to_processed(path):
    processed_dir.mkdir(parents=True, exist_ok=True)
    path.replace(processed_dir / path.name)

def main():

    report = load_report(report_path)

    files = sorted(data_dir.glob("*.jsonl"))


    if not files:
        print("Нових файлів немає")
    else:
        for orders_path in files:
            summary = summarize_file(orders_path)
            date = orders_path.stem.split("_")[-1]
            report[date] = summary
            print(f"Date: {date}, orders_cnt: {summary['orders_cnt']}, total_amount: {summary['total_amount']:.2f}")
        save_report(report, report_path)
        for orders_path in files:
            move_to_processed(orders_path)

if __name__ == "__main__":
    main()