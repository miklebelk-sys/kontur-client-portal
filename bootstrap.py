"""Подготовка учебной базы при первом запуске контейнера.

Пароль не печатается, не логируется и не сохраняется в файлах: сервер хранит
только соль и хеш. Значение берётся из PORTAL_TRAINING_PASSWORD, если процесс
его унаследовал, иначе запрашивается интерактивно с скрытым вводом.
"""
import argparse
import getpass
import os
import sys
from pathlib import Path

from server import initialize


def main():
    parser = argparse.ArgumentParser(description="Создание учебной базы портала")
    parser.add_argument("--port", type=int, default=8775)
    parser.add_argument("--data-dir", type=Path, default=Path(__file__).resolve().parent / "runtime")
    args = parser.parse_args()

    db = args.data_dir / "portal.sqlite3"
    if db.exists():
        print("Учебная база уже существует, данные сохранены.")
        return

    password = os.environ.get("PORTAL_TRAINING_PASSWORD", "")
    if password:
        print("Пароль берётся из PORTAL_TRAINING_PASSWORD, значение не выводится.")
    else:
        if not sys.stdin.isatty():
            sys.exit(
                "Для первого запуска нужен интерактивный ввод пароля.\n"
                "Выполните: docker compose run --rm --entrypoint python portal bootstrap.py\n"
                "Затем: docker compose up -d"
            )
        password = getpass.getpass("Учебный пароль (от 10 символов): ")
        confirm = getpass.getpass("Повторите пароль: ")
        if password != confirm:
            sys.exit("Пароли различаются. Запустите контейнер ещё раз.")

    try:
        initialize(db, password)
    except ValueError as error:
        sys.exit(str(error))
    finally:
        del password

    print(f"Учебная база готова: {db}")


if __name__ == "__main__":
    main()