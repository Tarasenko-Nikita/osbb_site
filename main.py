from fastapi import FastAPI, HTTPException  # веб-фреймворк FastAPI та HTTP-виключення
from fastapi.responses import FileResponse, RedirectResponse  # відповіді для віддачі файлів та редиректів
from fastapi.staticfiles import StaticFiles  # підключення статичних файлів
from pydantic import BaseModel  # базовий клас для валідації вхідних даних
from datetime import date  # робота з датами
from fastapi import FastAPI, HTTPException, Query  # FastAPI, виключення та параметри запиту
from sqlalchemy import Column, ForeignKey, Integer, Numeric, Text, Float, Date, String, create_engine  # типи колонок, ключі та створення підключення до БД
from sqlalchemy.orm import declarative_base, relationship, sessionmaker  # базовий клас моделей, зв'язки та фабрика сесій ORM
from sqlalchemy.exc import IntegrityError  # виключення при порушенні цілісності даних у БД
from config import CONNECTION_STRING  # дані з параметрами підключення до PostgreSQL
import bcrypt  # бібліотека для хешування та перевірки паролів

# Отримуємо дані з файлу config.py
# драйвер підключення до БД
driver = CONNECTION_STRING["driver"]
# ім'я користувача БД
user = CONNECTION_STRING["user"]
# пароль користувача БД
password = CONNECTION_STRING["password"]
# адреса хоста БД
host = CONNECTION_STRING["host"]
# порт підключення до БД
port = CONNECTION_STRING["port"]
# назва бази даних
db_name = CONNECTION_STRING["db_name"]

# Створюємо об'єкт доступу до бази даних, який керує з'єднаннями
engine = create_engine(f"{driver}://{user}:{password}@{host}:{port}/{db_name}")
# Створюємо базовий клас-шаблон для всіх класів таблиць
Base = declarative_base()
# Створюємо сесію для взаємодії з базою даних
Session = sessionmaker(bind=engine)
# тариф для обрахунку витрат за утримання будинку
TARIFF = 12.00

# модель таблиці ОСББ (associations)
class Associations(Base):
    __tablename__ = "associations"
    association_id = Column(Integer, primary_key=True, autoincrement=True)
    name = Column(String(100), unique=True, nullable=False)
    registered_address = Column(String(500), unique=True, nullable=False)
    edrpou = Column(String(20), unique=True, nullable=False)
    buildings = relationship("Building", back_populates="association")

# модель таблиці будинків (building)
class Building(Base):
    __tablename__ = "building"
    building_id = Column(Integer, primary_key=True, autoincrement=True)
    address = Column(String(500))
    association_id = Column(Integer, ForeignKey("associations.association_id"), nullable=False)
    association = relationship("Associations", back_populates="buildings")
    sections = relationship("Section", back_populates="building")

# модель таблиці під'їздів/секцій (section)
class Section(Base):
    __tablename__ = "section"
    section_id = Column(Integer, primary_key=True, autoincrement=True)
    number = Column(Integer)
    building_id = Column(Integer, ForeignKey("building.building_id"), nullable=False)
    building = relationship("Building", back_populates="sections")
    apartments = relationship("Apartment", back_populates="section")

# модель таблиці квартир (apartment)
class Apartment(Base):
    __tablename__ = "apartment"
    apartment_id = Column(Integer, primary_key=True, autoincrement=True)
    number = Column(Integer)
    floor = Column(Integer)
    type = Column(String(20))
    area = Column(Numeric(20, 2))
    section_id = Column(Integer, ForeignKey("section.section_id"), nullable=False)
    section = relationship("Section", back_populates="apartments")
    personal_accounts = relationship("PersonalAccount", back_populates="apartment")
    ownerships = relationship("Ownership", back_populates="apartment")

# модель таблиці власників/користувачів (owner)
class Owner(Base):
    __tablename__ = "owner"
    owner_id = Column(Integer, primary_key=True, autoincrement=True)
    surname = Column(String(30), nullable=False)
    first_name = Column(String(30), nullable=False)
    patronymic = Column(String(30), nullable=False)
    phone = Column(String(20), unique=True, nullable=False)
    email = Column(String(50), unique=True, nullable=False)
    password = Column(Text, nullable=False)
    role = Column(String, default="user", nullable=False)
    ownerships = relationship("Ownership", back_populates="owner")

# модель таблиці особових рахунків (personal_account)
class PersonalAccount(Base):
    __tablename__ = "personal_account"
    pa_id = Column(Integer, primary_key=True, autoincrement=True)
    pa_number = Column(Integer, unique=True)
    balance = Column(Numeric(20, 2), nullable=False, default=0.00)
    apartment_id = Column(Integer, ForeignKey("apartment.apartment_id"), nullable=False)
    apartment = relationship("Apartment", back_populates="personal_accounts")
    transactions = relationship("FinancialTransactions", back_populates="personal_account")

# модель таблиці прав власності (ownership)
class Ownership(Base):
    __tablename__ = "ownership"
    ownership_id = Column(Integer, primary_key=True, autoincrement=True)
    owner_id = Column(Integer, ForeignKey("owner.owner_id"), nullable=False)
    apartment_id = Column(Integer, ForeignKey("apartment.apartment_id"), nullable=False)
    part = Column(Numeric)
    owner = relationship("Owner", back_populates="ownerships")
    apartment = relationship("Apartment", back_populates="ownerships")

# модель таблиці фінансових операцій (financial_transactions)
class FinancialTransactions(Base):
    __tablename__ = "financial_transactions"
    finances_id = Column(Integer, primary_key=True, autoincrement=True)
    type = Column(String(20))
    appointment = Column(String(20))
    sum = Column(Numeric(20, 2))
    date = Column(Date)
    pa_id = Column(Integer, ForeignKey("personal_account.pa_id"), nullable=False)
    personal_account = relationship("PersonalAccount", back_populates="transactions")

# схема вхідних даних для створення/оновлення ОСББ
class AssociationsCreate(BaseModel):
    name: str
    registered_address: str
    edrpou: str

# схема вхідних даних для створення/оновлення будинку
class BuildingCreate(BaseModel):
    address: str
    association_id: int

# схема вхідних даних для створення/оновлення секції
class SectionCreate(BaseModel):
    number: int
    building_id: int

# схема вхідних даних для створення/оновлення квартири
class ApartmentCreate(BaseModel):
    number: int
    floor: int
    type: str
    area: float
    section_id: int

# схема вхідних даних для створення/оновлення власника
class OwnerCreate(BaseModel):
    surname: str
    first_name: str
    patronymic: str
    phone: str
    email: str
    password: str
    role: str | None = "user"

# схема вхідних даних для створення/оновлення особового рахунку
class PersonalAccountCreate(BaseModel):
    pa_number: int
    balance: float
    apartment_id: int

# схема вхідних даних для створення/оновлення права власності
class OwnershipCreate(BaseModel):
    owner_id: int
    apartment_id: int
    part: float

# схема вхідних даних для створення/оновлення фінансової транзакції
class FinancialTransactionsCreate(BaseModel):
    type: str
    appointment: str
    sum: float
    date: date
    pa_id: int

# схема вхідних даних для авторизації користувача
class LoginRequest(BaseModel):
    identifier: str  # email або телефон
    password: str

# схема вхідних даних для реєстрації нового власника
class RegisterRequest(BaseModel):
    surname: str
    first_name: str
    patronymic: str
    phone: str
    email: str
    pa_number: int
    password: str
    role: str = "user"

# схема вхідних даних для проведення оплати
class PayRequest(BaseModel):
    pa_number: int | None = None
    owner_id: int | None = None
    type: str = "Оплата"
    appointment: str = "Утримання будинку"

# підключаємо fastapi
app = FastAPI()
# монтуємо папку static для роздачі CSS, JS та зображень
app.mount("/static", StaticFiles(directory="static"), name="static")

# словник відповідності назв таблиць до класів моделей SQLAlchemy
TABLES = {
    "associations": Associations,
    "building": Building,
    "section": Section,
    "apartment": Apartment,
    "owner": Owner,
    "personal_account": PersonalAccount,
    "ownership": Ownership,
    "financial_transactions": FinancialTransactions,
}

# перенаправлення з кореневого URL на сторінку про сайт
@app.get("/")
def read_root():
    return RedirectResponse(url="/about.html")

# відображення HTML-сторінки про сайт
@app.get("/about.html")
def about_page():
    return FileResponse("templates/about.html")

# відображення HTML-сторінки входу
@app.get("/login.html")
def login_page():
    return FileResponse("templates/login.html")

# відображення HTML-сторінки реєстрації
@app.get("/registration.html")
def registration_page():
    return FileResponse("templates/registration.html")

# відображення головної HTML-сторінки кабінету
@app.get("/index.html")
def index_page():
    return FileResponse("templates/index.html")

# отримання списку всіх доступних таблиць
@app.get("/tables")
def get_tables_list():
    return {"tables": list(TABLES.keys())}

# отримання списку всіх ОСББ
@app.get("/associations")
def get_students():
    session = Session()
    try:
        associations = session.query(Associations).all()
        return [
            {
                "association_id": a.association_id,
                "name": a.name,
                "registered_address": a.registered_address,
                "edrpou": a.edrpou,
            }
            for a in associations
        ]
    finally:
        session.close()

# отримання списку всіх будинків
@app.get("/building")
def get_students():
    session = Session()
    try:
        building = session.query(Building).all()
        return [
            {
                "building_id": b.building_id,
                "address": b.address,
                "association_id": b.association_id,
            }
            for b in building
        ]
    finally:
        session.close()

# отримання списку всіх секцій (під'їздів)
@app.get("/section")
def get_students():
    session = Session()
    try:
        section = session.query(Section).all()
        return [
            {
                "section_id": s.section_id,
                "number": s.number,
                "building_id": s.building_id,
            }
            for s in section
        ]
    finally:
        session.close()

# отримання списку всіх квартир
@app.get("/apartment")
def get_students():
    session = Session()
    try:
        apartment = session.query(Apartment).all()
        return [
            {
                "apartment_id": a.apartment_id,
                "number": a.number,
                "floor": a.floor,
                "type": a.type,
                "area": a.area,
                "section_id": a.section_id,
            }
            for a in apartment
        ]
    finally:
        session.close()

# отримання списку всіх власників
@app.get("/owner")
def get_students():
    session = Session()
    try:
        owner = session.query(Owner).all()
        return [
            {
                "owner_id": o.owner_id,
                "surname": o.surname,
                "first_name": o.first_name,
                "patronymic": o.patronymic,
                "phone": o.phone,
                "email": o.email,
                "password": o.password,
                "role": o.role,
            }
            for o in owner
        ]
    finally:
        session.close()

# отримання списку всіх особових рахунків
@app.get("/personal_account")
def get_students():
    session = Session()
    try:
        personal_account = session.query(PersonalAccount).all()
        return [
            {
                "pa_id": p.pa_id,
                "pa_number": p.pa_number,
                "balance": p.balance,
                "apartment_id": p.apartment_id,
            }
            for p in personal_account
        ]
    finally:
        session.close()

# отримання списку всіх записів власності
@app.get("/ownership")
def get_students():
    session = Session()
    try:
        ownership = session.query(Ownership).all()
        return [
            {
                "ownership_id": o.ownership_id,
                "owner_id": o.owner_id,
                "apartment_id": o.apartment_id,
                "part": o.part,
            }
            for o in ownership
        ]
    finally:
        session.close()

# отримання списку всіх фінансових транзакцій
@app.get("/financial_transactions")
def get_students():
    session = Session()
    try:
        financial_transactions = session.query(FinancialTransactions).all()
        return [
            {
                "finances_id": f.finances_id,
                "type": f.type,
                "appointment": f.appointment,
                "sum": f.sum,
                "date": f.date,
                "pa_id": f.pa_id,
            }
            for f in financial_transactions
        ]
    finally:
        session.close()

# отримання колонок та всіх рядків таблиці за її назвою
@app.get("/tables/{table_name}")
def get_table_rows(table_name: str):
    model = TABLES.get(table_name.strip().lower())
    if not model:
        raise HTTPException(status_code=404, detail="Table not found")
    session = Session()
    try:
        columns = [col.name for col in model.__table__.columns]
        rows = session.query(model).all()
        data = [
            {col: getattr(row, col) for col in columns}
            for row in rows
        ]
        return {
            "table": model.__tablename__,
            "columns": columns,
            "rows": data,
        }
    finally:
        session.close()

# створення нового запису ОСББ
@app.post("/associations")
def create_association(item: AssociationsCreate):
    session = Session()
    try:
        new_item = Associations(name=item.name, registered_address=item.registered_address, edrpou=item.edrpou,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "association_id": new_item.association_id,
            "name": new_item.name,
            "registered_address": new_item.registered_address,
            "edrpou": new_item.edrpou,
        }
    finally:
        session.close()

# оновлення запису ОСББ за ID
@app.put("/associations/{association_id}")
def update_association(association_id: int, item: AssociationsCreate):
    session = Session()
    try:
        db_item = (session.query(Associations).filter(Associations.association_id == association_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Association not found")
        db_item.name = item.name
        db_item.registered_address = item.registered_address
        db_item.edrpou = item.edrpou
        session.commit()
        session.refresh(db_item)
        return {
            "association_id": db_item.association_id,
            "name": db_item.name,
            "registered_address": db_item.registered_address,
            "edrpou": db_item.edrpou,
        }
    finally:
        session.close()

# видалення запису ОСББ за ID
@app.delete("/associations/{association_id}")
def delete_association(association_id: int):
    session = Session()
    try:
        db_item = (session.query(Associations).filter(Associations.association_id == association_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Association not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": association_id}
    finally:
        session.close()

# створення нового запису будинку
@app.post("/building")
def create_building(item: BuildingCreate):
    session = Session()
    try:
        new_item = Building(address=item.address, association_id=item.association_id,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "building_id": new_item.building_id,
            "address": new_item.address,
            "association_id": new_item.association_id,
        }
    finally:
        session.close()

# оновлення запису будинку за ID
@app.put("/building/{building_id}")
def update_building(building_id: int, item: BuildingCreate):
    session = Session()
    try:
        db_item = (session.query(Building).filter(Building.building_id == building_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Building not found")
        db_item.address = item.address
        db_item.association_id = item.association_id
        session.commit()
        session.refresh(db_item)
        return {
            "building_id": db_item.building_id,
            "address": db_item.address,
            "association_id": db_item.association_id,
        }
    finally:
        session.close()

# видалення запису будинку за ID
@app.delete("/building/{building_id}")
def delete_building(building_id: int):
    session = Session()
    try:
        db_item = (session.query(Building).filter(Building.building_id == building_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Building not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": building_id}
    finally:
        session.close()

# створення нового запису секції
@app.post("/section")
def create_section(item: SectionCreate):
    session = Session()
    try:
        new_item = Section(number=item.number, building_id=item.building_id,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "section_id": new_item.section_id,
            "number": new_item.number,
            "building_id": new_item.building_id,
        }
    finally:
        session.close()

# оновлення запису секції за ID
@app.put("/section/{section_id}")
def update_section(section_id: int, item: SectionCreate):
    session = Session()
    try:
        db_item = (session.query(Section).filter(Section.section_id == section_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Section not found")
        db_item.number = item.number
        db_item.building_id = item.building_id
        session.commit()
        session.refresh(db_item)
        return {
            "section_id": db_item.section_id,
            "number": db_item.number,
            "building_id": db_item.building_id,
        }
    finally:
        session.close()

# видалення запису секції за ID
@app.delete("/section/{section_id}")
def delete_section(section_id: int):
    session = Session()
    try:
        db_item = (session.query(Section).filter(Section.section_id == section_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Section not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": section_id}
    finally:
        session.close()

# створення нового запису квартири
@app.post("/apartment")
def create_apartment(item: ApartmentCreate):
    session = Session()
    try:
        new_item = Apartment(number=item.number, floor=item.floor, type=item.type, area=item.area, section_id=item.section_id,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "apartment_id": new_item.apartment_id,
            "number": new_item.number,
            "floor": new_item.floor,
            "type": new_item.type,
            "area": new_item.area,
            "section_id": new_item.section_id,
        }
    finally:
        session.close()

# оновлення запису квартири за ID
@app.put("/apartment/{apartment_id}")
def update_apartment(apartment_id: int, item: ApartmentCreate):
    session = Session()
    try:
        db_item = (session.query(Apartment).filter(Apartment.apartment_id == apartment_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Apartment not found")
        db_item.number = item.number
        db_item.floor = item.floor
        db_item.type = item.type
        db_item.area = item.area
        db_item.section_id = item.section_id
        session.commit()
        session.refresh(db_item)
        return {
            "apartment_id": db_item.apartment_id,
            "number": db_item.number,
            "floor": db_item.floor,
            "type": db_item.type,
            "area": db_item.area,
            "section_id": db_item.section_id,
        }
    finally:
        session.close()

# видалення запису квартири за ID
@app.delete("/apartment/{apartment_id}")
def delete_apartment(apartment_id: int):
    session = Session()
    try:
        db_item = (session.query(Apartment).filter(Apartment.apartment_id == apartment_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Apartment not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": apartment_id}
    finally:
        session.close()

# створення нового власника з хешуванням пароля
@app.post("/owner")
def create_owner(item: OwnerCreate):
    session = Session()
    try:
        hashed_password = bcrypt.hashpw(item.password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")
        new_item = Owner(
            surname=item.surname,
            first_name=item.first_name,
            patronymic=item.patronymic,
            phone=item.phone,
            email=item.email,
            password=hashed_password,
            role=item.role,
        )
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "owner_id": new_item.owner_id,
            "surname": new_item.surname,
            "first_name": new_item.first_name,
            "patronymic": new_item.patronymic,
            "phone": new_item.phone,
            "email": new_item.email,
            "role": new_item.role,
        }
    finally:
        session.close()

# оновлення даних власника за ID з повторним хешуванням пароля
@app.put("/owner/{owner_id}")
def update_owner(owner_id: int, item: OwnerCreate):
    session = Session()
    try:
        db_item = (session.query(Owner).filter(Owner.owner_id == owner_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Owner not found")
        hashed_password = bcrypt.hashpw(item.password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")
        db_item.surname = item.surname
        db_item.first_name = item.first_name
        db_item.patronymic = item.patronymic
        db_item.phone = item.phone
        db_item.email = item.email
        db_item.password = hashed_password
        db_item.role = item.role
        session.commit()
        session.refresh(db_item)
        return {
            "owner_id": db_item.owner_id,
            "surname": db_item.surname,
            "first_name": db_item.first_name,
            "patronymic": db_item.patronymic,
            "phone": db_item.phone,
            "email": db_item.email,
            "role": db_item.role,
        }
    finally:
        session.close()

# видалення власника за ID
@app.delete("/owner/{owner_id}")
def delete_owner(owner_id: int):
    session = Session()
    try:
        db_item = (session.query(Owner).filter(Owner.owner_id == owner_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Owner not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": owner_id}
    finally:
        session.close()

# створення нового особового рахунку
@app.post("/personal_account")
def create_personal_account(item: PersonalAccountCreate):
    session = Session()
    try:
        new_item = PersonalAccount(pa_number=item.pa_number, balance=item.balance, apartment_id=item.apartment_id,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "pa_id": new_item.pa_id,
            "pa_number": new_item.pa_number,
            "balance": new_item.balance,
            "apartment_id": new_item.apartment_id,
        }
    finally:
        session.close()

# оновлення особового рахунку за ID
@app.put("/personal_account/{pa_id}")
def update_personal_account(pa_id: int, item: PersonalAccountCreate):
    session = Session()
    try:
        db_item = (session.query(PersonalAccount).filter(PersonalAccount.pa_id == pa_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Personal account not found")
        db_item.pa_number = item.pa_number
        db_item.balance = item.balance
        db_item.apartment_id = item.apartment_id
        session.commit()
        session.refresh(db_item)
        return {
            "pa_id": db_item.pa_id,
            "pa_number": db_item.pa_number,
            "balance": db_item.balance,
            "apartment_id": db_item.apartment_id,
        }
    finally:
        session.close()

# видалення особового рахунку за ID
@app.delete("/personal_account/{pa_id}")
def delete_personal_account(pa_id: int):
    session = Session()
    try:
        db_item = (session.query(PersonalAccount).filter(PersonalAccount.pa_id == pa_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Personal account not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": pa_id}
    finally:
        session.close()

# створення нового запису власності
@app.post("/ownership")
def create_ownership(item: OwnershipCreate):
    session = Session()
    try:
        new_item = Ownership(owner_id=item.owner_id, apartment_id=item.apartment_id, part=item.part,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "ownership_id": new_item.ownership_id,
            "owner_id": new_item.owner_id,
            "apartment_id": new_item.apartment_id,
            "part": new_item.part,
        }
    finally:
        session.close()

# оновлення запису власності за ID
@app.put("/ownership/{ownership_id}")
def update_ownership(ownership_id: int, item: OwnershipCreate):
    session = Session()
    try:
        db_item = (session.query(Ownership).filter(Ownership.ownership_id == ownership_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Ownership not found")
        db_item.owner_id = item.owner_id
        db_item.apartment_id = item.apartment_id
        db_item.part = item.part
        session.commit()
        session.refresh(db_item)
        return {
            "ownership_id": db_item.ownership_id,
            "owner_id": db_item.owner_id,
            "apartment_id": db_item.apartment_id,
            "part": db_item.part,
        }
    finally:
        session.close()

# видалення запису власності за ID
@app.delete("/ownership/{ownership_id}")
def delete_ownership(ownership_id: int):
    session = Session()
    try:
        db_item = (session.query(Ownership).filter(Ownership.ownership_id == ownership_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Ownership not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": ownership_id}
    finally:
        session.close()

# створення нової фінансової транзакції
@app.post("/financial_transactions")
def create_financial_transaction(item: FinancialTransactionsCreate):
    session = Session()
    try:
        new_item = FinancialTransactions(type=item.type, appointment=item.appointment, sum=item.sum, date=item.date, pa_id=item.pa_id,)
        session.add(new_item)
        session.commit()
        session.refresh(new_item)
        return {
            "finances_id": new_item.finances_id,
            "type": new_item.type,
            "appointment": new_item.appointment,
            "sum": new_item.sum,
            "date": new_item.date,
            "pa_id": new_item.pa_id,
        }
    finally:
        session.close()

# оновлення фінансової транзакції за ID
@app.put("/financial_transactions/{finances_id}")
def update_financial_transaction(finances_id: int, item: FinancialTransactionsCreate):
    session = Session()
    try:
        db_item = (session.query(FinancialTransactions).filter(FinancialTransactions.finances_id == finances_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Financial transaction not found")
        db_item.type = item.type
        db_item.appointment = item.appointment
        db_item.sum = item.sum
        db_item.date = item.date
        db_item.pa_id = item.pa_id
        session.commit()
        session.refresh(db_item)
        return {
            "finances_id": db_item.finances_id,
            "type": db_item.type,
            "appointment": db_item.appointment,
            "sum": db_item.sum,
            "date": db_item.date,
            "pa_id": db_item.pa_id,
        }
    finally:
        session.close()

# видалення фінансової транзакції за ID
@app.delete("/financial_transactions/{finances_id}")
def delete_financial_transaction(finances_id: int):
    session = Session()
    try:
        db_item = (session.query(FinancialTransactions).filter(FinancialTransactions.finances_id == finances_id).first())
        if not db_item:
            raise HTTPException(status_code=404, detail="Financial transaction not found")
        session.delete(db_item)
        session.commit()
        return {"deleted_id": finances_id}
    finally:
        session.close()

# авторизація користувача за email або телефоном та паролем
@app.post("/login")
def login(data: LoginRequest):
    session = Session()
    try:
        owner = (session.query(Owner).filter((Owner.email == data.identifier) | (Owner.phone == data.identifier)).first())
        if not owner or not bcrypt.checkpw(data.password.encode("utf-8"), owner.password.encode("utf-8")):
            raise HTTPException(status_code=401, detail="Невірний email/телефон або пароль")
        ownership = session.query(Ownership).filter(Ownership.owner_id == owner.owner_id).first()
        account = None
        if ownership:
            account = (session.query(PersonalAccount).filter(PersonalAccount.apartment_id == ownership.apartment_id).first())
        return {
            "owner_id": owner.owner_id,
            "surname": owner.surname,
            "first_name": owner.first_name,
            "patronymic": owner.patronymic,
            "email": owner.email,
            "phone": owner.phone,
            "role": owner.role or "user",
            "pa_number": account.pa_number if account else None,
        }
    finally:
        session.close()

# реєстрація нового власника та прив'язка до особового рахунку
@app.post("/register")
def register_owner(data: RegisterRequest):
    session = Session()
    try:
        account = (session.query(PersonalAccount).filter(PersonalAccount.pa_number == data.pa_number).first())
        if not account:
            raise HTTPException(status_code=404, detail="Особовий рахунок не знайдено",)
        existing_owner = (
            session.query(Owner).filter((Owner.email == data.email) | (Owner.phone == data.phone)).first())
        if existing_owner:
            raise HTTPException(status_code=409, detail="Користувач з таким email або телефоном уже існує",)
        hashed_password = bcrypt.hashpw(data.password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")
        new_owner = Owner(
            surname=data.surname,
            first_name=data.first_name,
            patronymic=data.patronymic,
            phone=data.phone,
            email=data.email,
            password=hashed_password,
            role="user",
        )
        session.add(new_owner)
        session.flush()
        new_ownership = Ownership(
            owner_id=new_owner.owner_id,
            apartment_id=account.apartment_id,
            part=1.0,
        )
        session.add(new_ownership)
        session.commit()
        session.refresh(new_owner)
        session.refresh(new_ownership)
        return {
            "owner_id": new_owner.owner_id,
            "surname": new_owner.surname,
            "first_name": new_owner.first_name,
            "patronymic": new_owner.patronymic,
            "phone": new_owner.phone,
            "email": new_owner.email,
            "role": new_owner.role,
            "apartment_id": account.apartment_id,
            "ownership_id": new_ownership.ownership_id,
            "part": new_ownership.part,
        }
    except IntegrityError:
        session.rollback()
        raise HTTPException(
            status_code=409,
            detail="Конфлікт унікальних даних під час реєстрації",
        )
    except HTTPException:
        session.rollback()
        raise
    except Exception:
        session.rollback()
        raise
    finally:
        session.close()

# отримання контексту користувача (квартира, адреса будинку, назва ОСББ)
@app.get("/context")
def get_user_context(pa_number: int):
    session = Session()
    try:
        account = (session.query(PersonalAccount).filter(PersonalAccount.pa_number == pa_number).first())
        if not account:
            raise HTTPException(status_code=404, detail="Особовий рахунок не знайдено")
        apartment = account.apartment
        section = apartment.section if apartment else None
        building = section.building if section else None
        association = building.association if building else None
        return {
            "pa_number": account.pa_number,
            "apartment_id": apartment.apartment_id if apartment else None,
            "apartment_number": apartment.number if apartment else None,
            "address": building.address if building else None,
            "association_id": association.association_id if association else None,
            "association_name": association.name if association else None,
        }
    finally:
        session.close()

# отримання балансу та історії транзакцій користувача за особовим рахунком
@app.get("/my-transactions")
def get_my_transactions(pa_number: int):
    session = Session()
    try:
        account = (session.query(PersonalAccount).filter(PersonalAccount.pa_number == pa_number).first())
        if not account:
            raise HTTPException(status_code=404, detail="Особовий рахунок не знайдено")
        rows_orm = (session.query(FinancialTransactions).filter(FinancialTransactions.pa_id == account.pa_id).order_by(FinancialTransactions.date.desc(), FinancialTransactions.finances_id.desc()).all())
        columns = [col.name for col in FinancialTransactions.__table__.columns]
        rows = [
            {col: getattr(row, col) for col in columns}
            for row in rows_orm
        ]
        return {
            "table": FinancialTransactions.__tablename__,
            "pa_number": account.pa_number,
            "balance": float(account.balance) if account.balance is not None else 0.0,
            "columns": columns,
            "rows": rows,
        }
    finally:
        session.close()

# визначення ID голови ОСББ за номером особового рахунку або owner_id
def get_editor_association_id(session, owner_id: int | None, pa_number: int | None) -> int | None:
    if pa_number is not None:
        account = (session.query(PersonalAccount).filter(PersonalAccount.pa_number == pa_number).first())
        if account and account.apartment and account.apartment.section and account.apartment.section.building:
            return account.apartment.section.building.association_id
    if owner_id is not None:
        ownership = (session.query(Ownership).filter(Ownership.owner_id == owner_id).first())
        if ownership and ownership.apartment and ownership.apartment.section and ownership.apartment.section.building:
            return ownership.apartment.section.building.association_id
    return None

# отримання списку таблиць, доступних для голови ОСББ (editor)
@app.get("/editor/tables")
def get_editor_tables_list():
    return {"tables": list(TABLES.keys())}

# отримання даних таблиці, відфільтрованих для голови ОСББ (editor)
@app.get("/editor/tables/{table_name}")
def get_editor_table_rows(
    table_name: str,
    owner_id: int | None = Query(default=None),
    pa_number: int | None = Query(default=None),
):
    clean_name = table_name.strip().lower()
    model = TABLES.get(clean_name)
    if not model:
        raise HTTPException(status_code=404, detail="Table not found")
    session = Session()
    try:
        assoc_id = get_editor_association_id(session, owner_id, pa_number)
        if assoc_id is None:
            raise HTTPException(status_code=403, detail="Не вдалося визначити ОСББ голови")
        building_ids = [
            b.building_id
            for b in session.query(Building).filter(Building.association_id == assoc_id).all()
        ]
        section_ids = (
            [s.section_id for s in session.query(Section).filter(Section.building_id.in_(building_ids)).all()]
            if building_ids else []
        )
        apartment_ids = (
            [a.apartment_id for a in session.query(Apartment).filter(Apartment.section_id.in_(section_ids)).all()]
            if section_ids else []
        )
        pa_ids = (
            [p.pa_id for p in session.query(PersonalAccount).filter(PersonalAccount.apartment_id.in_(apartment_ids)).all()]
            if apartment_ids else []
        )
        owner_ids = (
            [
                row[0]
                for row in session.query(Ownership.owner_id)
                .filter(Ownership.apartment_id.in_(apartment_ids))
                .distinct()
                .all()
            ]
            if apartment_ids else []
        )
        if clean_name == "associations":
            rows_orm = session.query(Associations).filter(Associations.association_id == assoc_id).all()
        elif clean_name == "building":
            rows_orm = session.query(Building).filter(Building.association_id == assoc_id).all()
        elif clean_name == "section":
            rows_orm = session.query(Section).filter(Section.building_id.in_(building_ids)).all()
        elif clean_name == "apartment":
            rows_orm = session.query(Apartment).filter(Apartment.section_id.in_(section_ids)).all()
        elif clean_name == "personal_account":
            rows_orm = session.query(PersonalAccount).filter(PersonalAccount.apartment_id.in_(apartment_ids)).all()
        elif clean_name == "ownership":
            rows_orm = session.query(Ownership).filter(Ownership.apartment_id.in_(apartment_ids)).all()
        elif clean_name == "owner":
            rows_orm = session.query(Owner).filter(Owner.owner_id.in_(owner_ids)).all()
        elif clean_name == "financial_transactions":
            rows_orm = session.query(FinancialTransactions).filter(FinancialTransactions.pa_id.in_(pa_ids)).all()
        else:
            rows_orm = []
        columns = [col.name for col in model.__table__.columns]
        if clean_name == "owner":
            columns = [c for c in columns if c != "password"]
        rows = [{col: getattr(row, col) for col in columns} for row in rows_orm]
        return {
            "table": model.__tablename__,
            "association_id": assoc_id,
            "columns": columns,
            "rows": rows,
        }
    finally:
        session.close()

# проведення оплати за утримання будинку та оновлення балансу
# поточна дата транзакції виставляється завдяки тригеру
@app.post("/pay")
def pay_osbb(data: PayRequest):
    session = Session()
    try:
        account = None
        if data.pa_number is not None:
            account = (session.query(PersonalAccount).filter(PersonalAccount.pa_number == data.pa_number).first())
        elif data.owner_id is not None:
            ownership = (session.query(Ownership).filter(Ownership.owner_id == data.owner_id).first())
            if ownership:
                account = (session.query(PersonalAccount).filter(PersonalAccount.apartment_id == ownership.apartment_id).first())
        if not account:
            raise HTTPException(status_code=404, detail="Особовий рахунок не знайдено")
        apartment = account.apartment
        if not apartment or apartment.area is None:
            raise HTTPException(status_code=400, detail="Площу квартири не знайдено")
        area = float(apartment.area)
        amount = round(area * TARIFF, 2)
        new_tx = FinancialTransactions(type=data.type, appointment=data.appointment, sum=amount, pa_id=account.pa_id,)
        session.add(new_tx)
        current_balance = float(account.balance) if account.balance is not None else 0.0
        account.balance = round(current_balance + amount, 2)
        session.commit()
        session.refresh(new_tx)
        session.refresh(account)
        return {
            "finances_id": new_tx.finances_id,
            "type": new_tx.type,
            "appointment": new_tx.appointment,
            "sum": float(new_tx.sum),
            "date": str(new_tx.date),
            "pa_id": new_tx.pa_id,
            "area": area,
            "tariff": TARIFF,
            "new_balance": float(account.balance),
        }
    except HTTPException:
        session.rollback()
        raise
    except Exception:
        session.rollback()
        raise HTTPException(status_code=500, detail="Помилка під час оплати")
    finally:
        session.close()