Структура проєкту:

└── osbb_site/
    ├── static/
    │   ├── images/
    │   │   └── apartments1.png
    │   ├── script.js
    │   └── styles.css
    ├── templates/
    │   ├── about.html
    │   ├── index.html
    │   ├── login.html
    │   └── registration.html
    ├── config.py
    └── main.py

Для копії проєкту з github треба виконати наступні команди:

	git clone https://github.com/Tarasenko-Nikita/osbb_site
	cd osbb_site

Щоб відновити базу даних необхідно:

	pg_dump -U <user> -h <host> -p <port> -d <database> -F p -f <path_to_file.sql>

, де 
	-U – ім’я користувача,
	-h – хост сервера,
	-d – назва бази даних,
	-F – формат виводу,
	-f – шлях до файлу для збереження бекапу. 

Потім для відновлення треба команда:

	psql -U <user> -d <database> -f <path_to_file.sql>.

Якщо бази ще не має, то виконайте:

	psql -U <user> -h <host> -p <port> -c "CREATE DATABASE <db_name>;"

Також, треба змінити config.py під власні потреби.

Щоб запустити застосунок, треба мати таку ж файлову структуру, та в папці проєкту запустити команду:

	python -m uvicorn main:app --reload

Після запуску вебзастосунок доступний за адресою:

	http://127.0.0.1:8000

Цей вебзастосунок призначений для обліку даних ОСББ. Він побудований на базі FastAPI та PostgreSQL. Програма підтримує базові CRUD-операції (створення, перегляд, оновлення та видалення записів) для сутностей системи й надає різний набір можливостей залежно від ролі користувача.