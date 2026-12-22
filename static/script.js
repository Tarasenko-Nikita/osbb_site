// базова адреса API (порожній рядок — запити йдуть на поточний домен)
const API_URL = "";
// ***текстові рядки <p>
// елемент привітання користувача
const greetings_el = document.getElementById("greetings");
// елемент адреси та квартири користувача
const adress_el = document.getElementById("adress");
// елемент відображення ролі користувача
const role_el = document.getElementById("role");
// кнопки на боковій панелі
// кнопка переходу на сторінку "Про сайт"
const about_btn = document.getElementById("about-btn");
// кнопка відкриття історії транзакцій
const tr_btn = document.getElementById("transactions-btn");
// кнопка відкриття панелі ОСББ / таблиць
const osbb_btn = document.getElementById("osbb-btn");
// кнопка виходу з акаунта
const logout_btn = document.getElementById("logout-btn");
// ***елементи first_container
// назва ОСББ у першому контейнері
const osbb_name_el = document.getElementById("osbb-name");
// таблиця транзакцій у першому контейнері
const table_bd = document.getElementById("table");
// поточний баланс особового рахунку
const current_balance_el = document.getElementById("current-balance");
// login елементи
// поле вводу email або телефону при вході
const email_number_box = document.getElementById("email-number-box");
// поле вводу пароля при вході
const password_box = document.getElementById("password-box");
// кнопка підтвердження входу
const btn_login = document.getElementById("btn-login");

// ***registration елементи
// поле вводу прізвища при реєстрації
const surname_r_box = document.getElementById("surname-r-box");
// поле вводу імені при реєстрації
const firstname_r_box = document.getElementById("firstname-r-box");
// поле вводу по батькові при реєстрації
const patronymic_r_box = document.getElementById("patronymic-r-box");
// поле вводу телефону при реєстрації
const phone_r_box = document.getElementById("phone-r-box");
// поле вводу email при реєстрації
const email_r_box = document.getElementById("email-r-box");
// поле вводу номера особового рахунку при реєстрації
const os_r_box = document.getElementById("os-r-box");
// поле вводу пароля при реєстрації
const password_r_box = document.getElementById("password-r-box");
// поле повторного вводу пароля при реєстрації
const password_again_r_box = document.getElementById("password-again-r-box");
// кнопка підтвердження реєстрації
const btn_registration = document.getElementById("btn-registration");

// ***контейнери та елементи керування
// контейнер співласника (баланс і транзакції)
const first_container = document.getElementById("first_container");
// кнопка оплати у першому контейнері
const pay_btn = document.getElementById("pay-btn");
// контейнер керування таблицями (editor / admin)
const second_container = document.getElementById("second_container");
// випадаючий список вибору таблиці
const section_choice = second_container ? second_container.querySelector("#section") : document.getElementById("section");
// таблиця для перегляду та редагування даних
const admin_table = second_container ? second_container.querySelector("table") : table_bd;
// назва ОСББ у другому контейнері
const editor_osbb_name_el = second_container ? second_container.querySelector("#osbb-name") : osbb_name_el;
// кнопка додавання нового рядка
const add_btn = document.getElementById("add-btn");
// кнопка видалення обраного рядка
const delete_btn = document.getElementById("delete-btn");
// кнопка редагування обраного рядка
const change_btn = document.getElementById("change-btn");
// модальне вікно додавання/редагування запису
const addModal = document.getElementById("addModal");
// контейнер динамічних полів форми
const addContainer = document.getElementById("add-container");
// кнопка збереження запису (POST або PUT)
const saveRowBtn = document.getElementById("saveRowBtn");
// прапорець режиму голови ОСББ (фільтрація за association_id)
let isEditorMode = false;

// словник первинних ключів для кожної таблиці БД
const PRIMARY_KEYS = {
    associations: "association_id",
    building: "building_id",
    section: "section_id",
    apartment: "apartment_id",
    owner: "owner_id",
    personal_account: "pa_id",
    ownership: "ownership_id",
    financial_transactions: "finances_id",
};

// ідентифікатор виділеного рядка таблиці
let selectedRowId = null;
// список назв колонок поточної таблиці
let attributes = [];
// назва поточної відкритої таблиці
let currentTable = "";
// об'єкт поточного авторизованого користувача з localStorage
let currentUser = JSON.parse(localStorage.getItem("currentUser") || "null");
// поточна роль користувача
let role = currentUser?.role || "guest";
// номер особового рахунку користувача
let pa_number = localStorage.getItem("pa_number") || currentUser?.pa_number || null;

// *** about.html *** \
// перевірка авторизації на сторінці кабінету та редирект гостя на about.html
const isDashboardPage = Boolean(first_container || second_container || tr_btn || osbb_btn);
if (isDashboardPage && !currentUser) {
    window.location.href = "about.html";
}

// обробник кнопки виходу з акаунта та повернення на about.html
if (logout_btn) {
    logout_btn.addEventListener("click", () => {
        localStorage.removeItem("currentUser");
        localStorage.removeItem("pa_number");
        window.location.href = "about.html";
    });
}

// *** login.html *** \\
// обробник входу користувача в систему
if (btn_login) {
    btn_login.addEventListener("click", async () => {
        const identifier = email_number_box.value.trim();
        const password = password_box.value;

        if (!identifier || !password) {
            alert("Введіть email/телефон та пароль!");
            return;
        }

        try {
            const response = await fetch(`${API_URL}/login`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ identifier, password }),
            });
            const data = await response.json();
            if (!response.ok) {
                alert(data.detail || "Невірні дані для входу.");
                return;
            }

            localStorage.setItem("currentUser", JSON.stringify(data));
            currentUser = data;
            role = data.role || "user";

            if (data.pa_number) {
                pa_number = String(data.pa_number);
                localStorage.setItem("pa_number", pa_number);
            } else if (!pa_number) {
                localStorage.removeItem("pa_number");
            }

            window.location.href = "index.html";
        } catch (err) {
            console.error(err);
            alert("Не вдалося з'єднатися з сервером!");
        }
    });
}

// *** registration.html *** \\
// обробник реєстрації нового власника та прив'язки до особового рахунку
if (btn_registration) {
    btn_registration.addEventListener("click", async () => {
        const surname = surname_r_box.value.trim();
        const first_name = firstname_r_box.value.trim();
        const patronymic = patronymic_r_box.value.trim();
        const phone = phone_r_box.value.trim();
        const email = email_r_box.value.trim();
        const raw_pa_number = os_r_box.value.trim();
        const input_pa_number = Number(raw_pa_number);
        const password = password_r_box.value;
        const passwordAgain = password_again_r_box.value;

        if (!surname || !first_name || !patronymic || !phone || !email || !raw_pa_number || !password) {
            alert("Заповніть усі обов'язкові поля!");
            return;
        }
        if (Number.isNaN(input_pa_number) || input_pa_number <= 0) {
            alert("Введіть коректний номер особового рахунку!");
            return;
        }
        if (password !== passwordAgain) {
            alert("Паролі не збігаються!");
            return;
        }

        try {
            const response = await fetch(`${API_URL}/register`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    surname,
                    first_name,
                    patronymic,
                    phone,
                    email,
                    pa_number: input_pa_number,
                    password,
                    role: "user",
                }),
            });
            const data = await response.json();
            if (!response.ok) {
                alert(data.detail || "Помилка реєстрації!");
                return;
            }

            pa_number = String(input_pa_number);
            localStorage.setItem("pa_number", pa_number);
            alert("Реєстрація успішна! Тепер увійдіть у систему.");
            window.location.href = "login.html";
        } catch (err) {
            console.error(err);
            alert("Не вдалося з'єднатися з сервером!");
        }
    });
}

// *** index.html *** \\
// завантаження контексту користувача (адреса, квартира, назва ОСББ)
async function loadUserContext() {
    if (!pa_number || !currentUser) return;

    try {
        const response = await fetch(`${API_URL}/context?pa_number=${encodeURIComponent(pa_number)}`);
        if (!response.ok) return;

        const ctx = await response.json();

        if (adress_el) {
            const aptPart = ctx.apartment_number ? `, кв. ${ctx.apartment_number}` : "";
            adress_el.textContent = ctx.address ? `${ctx.address}${aptPart}` : "Адресу не вказано";
        }

        if (osbb_name_el) {
            osbb_name_el.textContent = ctx.association_name || "ОСББ не вказано";
        }
        if (editor_osbb_name_el && ctx.association_name) {
            editor_osbb_name_el.textContent = ctx.association_name;
        }
    } catch (err) {
        console.error("Не вдалося завантажити контекст користувача:", err);
    }
}

// виведення привітання користувача в шапці
if (greetings_el && currentUser) {
    greetings_el.textContent = `Вітаємо, ${currentUser.surname} ${currentUser.first_name} ${currentUser.patronymic}!`;
}

// налаштування інтерфейсу залежно від ролі
if (role_el) {
    if (role === "user") {
        role_el.textContent = "Роль: співласник";
        if (osbb_btn) osbb_btn.hidden = true;
    } else if (role === "editor") {
        role_el.textContent = "Роль: голова ОСББ";
    } else if (role === "admin") {
        role_el.textContent = "Роль: адміністратор";
        if (tr_btn) tr_btn.hidden = true;
        if (adress_el) adress_el.hidden = true;
        if (first_container) first_container.hidden = true;
        if (second_container) second_container.hidden = false;
        if (editor_osbb_name_el) editor_osbb_name_el.textContent = "Усі таблиці бази даних";
        isEditorMode = false;
        loadTablesList();
    } else {
        role_el.textContent = "Роль: гість";
    }
}

// перемикання на вкладку історії транзакцій користувача
if (tr_btn) {
    tr_btn.addEventListener("click", async () => {
        if (first_container) first_container.hidden = false;
        if (second_container) second_container.hidden = true;
        if (addModal) addModal.hidden = true;
        await loadMyTransactions();
    });
}

// обробник кнопки "Сплатити": створює транзакцію (площа * TARIFF) та оновлює таблицю
if (pay_btn) {
    pay_btn.addEventListener("click", async () => {
        if (!pa_number && !currentUser?.owner_id) {
            alert("Не вдалося визначити користувача або особовий рахунок!");
            return;
        }
        try {
            const response = await fetch(`${API_URL}/pay`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    pa_number: pa_number ? Number(pa_number) : null,
                    owner_id: currentUser?.owner_id ?? null,
                    type: "Оплата",
                    appointment: "Утримання будинку",
                }),
            });

            const data = await response.json();
            if (!response.ok) {
                alert(data.detail || "Не вдалося виконати оплату!");
                return;
            }
            alert(`Оплату проведено!`);
            await loadMyTransactions();
        } catch (err) {
            console.error(err);
            alert("Не вдалося з'єднатися з сервером!");
        }
    });
}

// первинне завантаження контексту тільки для ролей із особовим рахунком
if (role !== "admin") {
    loadUserContext();
}

// побудова таблиці транзакцій користувача
function renderTableResult(result) {
    currentTable = result.table;
    attributes = result.columns || [];
    if (!table_bd) return;
    table_bd.innerHTML = "<tr></tr>";
    const headerRow = table_bd.rows[0];
    attributes.forEach(attr => {
        const th = document.createElement("th");
        th.textContent = attr;
        headerRow.appendChild(th);
    });
    (result.rows || []).forEach(item => {
        const row = table_bd.insertRow();
        attributes.forEach(attr => {
            const cell = row.insertCell();
            cell.textContent = item[attr] ?? "";
        });
        const rowId = item.finances_id ?? item.id ?? null;
        attachRowClick(row, rowId, table_bd);
    });
    selectedRowId = null;
}

// завантаження балансу та історії транзакцій поточного користувача
async function loadMyTransactions() {
    if (!pa_number) {
        alert("Не знайдено номер особового рахунку користувача!");
        return;
    }
    const response = await fetch(`/my-transactions?pa_number=${encodeURIComponent(pa_number)}`);
    if (!response.ok) {
        const errData = await response.json().catch(() => ({}));
        alert(errData.detail || "Не вдалося завантажити транзакції!");
        return;
    }
    const result = await response.json();
    if (current_balance_el) {
        current_balance_el.textContent = `Поточний баланс: ${result.balance} грн`;
    }
    renderTableResult(result);
}

// визначення назви первинного ключа поточної таблиці
function getPrimaryKey() {
    return PRIMARY_KEYS[currentTable] || attributes[0] || "id";
}

// формування базового URL для CRUD-запитів поточної таблиці
function getApiBaseUrl() {
    return `${API_URL}/${currentTable}`;
}

// прив'язка виділення рядка таблиці при кліку
function attachRowClick(row, rowId, targetTable = admin_table) {
    row.addEventListener("click", () => {
        if (targetTable) {
            targetTable.querySelectorAll("tr.selected").forEach(tr => tr.classList.remove("selected"));
        }
        row.classList.add("selected");
        selectedRowId = rowId;
    });
}

// формування JSON-тіла запиту з інпутів модального вікна
function buildPayload(inputs) {
    const payload = {};
    inputs.forEach(input => {
        const key = input.placeholder;
        const val = input.value.trim();
        payload[key] = val === "" ? null : val;
    });
    return payload;
}

// формування query-параметрів для фільтрації таблиць голови ОСББ
function buildEditorQuery() {
    const params = new URLSearchParams();
    if (currentUser?.owner_id) params.set("owner_id", currentUser.owner_id);
    if (pa_number) params.set("pa_number", pa_number);
    return params.toString();
}

// завантаження списку таблиць у <select id="section">
async function loadTablesList() {
    if (!section_choice) return;

    const endpoint = isEditorMode ? "/editor/tables" : "/tables";
    const response = await fetch(`${API_URL}${endpoint}`);
    if (!response.ok) {
        alert("Не вдалося завантажити список таблиць!");
        return;
    }

    const data = await response.json();
    section_choice.innerHTML = `<option value="">-- Оберіть таблицю --</option>`;

    (data.tables || []).forEach(tableName => {
        const option = document.createElement("option");
        option.value = tableName;
        option.textContent = tableName;
        section_choice.appendChild(option);
    });
}

// завантаження та побудова обраної таблиці з PostgreSQL через FastAPI
async function loadTableByName(name) {
    const cleanName = (name || "").trim().toLowerCase();
    if (!cleanName || !admin_table) return;

    let url = `${API_URL}/tables/${encodeURIComponent(cleanName)}`;
    if (isEditorMode) {
        url = `${API_URL}/editor/tables/${encodeURIComponent(cleanName)}?${buildEditorQuery()}`;
    }

    const response = await fetch(url);
    if (!response.ok) {
        alert("Таблицю з такою назвою в базі не знайдено!");
        return;
    }

    const result = await response.json();
    currentTable = result.table;
    attributes = result.columns;

    admin_table.innerHTML = "<tr></tr>";
    const headerRow = admin_table.rows[0];
    attributes.forEach(attr => {
        const th = document.createElement("th");
        th.textContent = attr;
        headerRow.appendChild(th);
    });

    const pk = getPrimaryKey();
    result.rows.forEach(item => {
        const row = admin_table.insertRow();
        attributes.forEach(attr => {
            const cell = row.insertCell();
            cell.textContent = item[attr] ?? "";
        });
        attachRowClick(row, item[pk], admin_table);
    });

    selectedRowId = null;
}

// повторне завантаження поточної таблиці після змін
async function refreshCurrentTable() {
    if (currentTable) {
        await loadTableByName(currentTable);
    } else if (section_choice && section_choice.value) {
        await loadTableByName(section_choice.value);
    }
}

// відкриття контейнера керування таблицями для admin або editor
if (osbb_btn) {
    osbb_btn.addEventListener("click", async () => {
        if (role !== "admin" && role !== "editor") {
            alert("Недостатньо прав!");
            return;
        }
        isEditorMode = role === "editor";
        if (first_container) first_container.hidden = true;
        if (second_container) second_container.hidden = false;
        await loadTablesList();
    });
}

// обробник зміни обраної таблиці у списку
if (section_choice) {
    section_choice.addEventListener("change", () => {
        if (section_choice.value) {
            loadTableByName(section_choice.value);
        }
    });
}

// відкриття модального вікна для додавання нового запису
if (add_btn) {
    add_btn.addEventListener("click", () => {
        if (attributes.length === 0) {
            alert("Спочатку оберіть таблицю!");
            return;
        }
        const pk = getPrimaryKey();
        addContainer.innerHTML = "";
        const editableAttributes = attributes.filter(attr => attr !== pk);

        editableAttributes.forEach(attribute => {
            const input = document.createElement("input");
            input.type = "text";
            input.placeholder = attribute;
            input.classList.add("rowInput");
            addContainer.appendChild(input);
            addContainer.appendChild(document.createElement("br"));
        });

        saveRowBtn.textContent = "Додати запис";
        addModal.hidden = false;
    });
}

// відкриття модального вікна для редагування виділеного рядка
if (change_btn) {
    change_btn.addEventListener("click", () => {
        if (selectedRowId === null) {
            alert("Оберіть рядок!");
            return;
        }
        const selectedTr = admin_table.querySelector("tr.selected");
        if (!selectedTr) {
            alert("Оберіть рядок!");
            return;
        }

        const pk = getPrimaryKey();
        const pkIndex = attributes.indexOf(pk);
        addContainer.innerHTML = "";

        attributes.forEach((attribute, idx) => {
            if (idx === pkIndex) return;
            const input = document.createElement("input");
            input.type = "text";
            input.placeholder = attribute;
            input.value = selectedTr.cells[idx]?.textContent ?? "";
            input.classList.add("editInput");
            addContainer.appendChild(input);
            addContainer.appendChild(document.createElement("br"));
        });

        saveRowBtn.textContent = "Зберегти зміни";
        addModal.hidden = false;
    });
}

// збереження нового (POST) або зміненого (PUT) рядка
if (saveRowBtn) {
    saveRowBtn.addEventListener("click", async () => {
        const editInputs = document.querySelectorAll(".editInput");
        if (editInputs.length > 0) {
            if (selectedRowId === null) {
                alert("Оберіть рядок!");
                return;
            }
            const payload = buildPayload(editInputs);
            const response = await fetch(`${getApiBaseUrl()}/${selectedRowId}`, {
                method: "PUT",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(payload),
            });
            if (!response.ok) {
                alert("Помилка при оновленні рядка!");
                return;
            }
            addContainer.innerHTML = "";
            addModal.hidden = true;
            await refreshCurrentTable();
            return;
        }

        const rowInputs = document.querySelectorAll(".rowInput");
        const payload = buildPayload(rowInputs);
        const response = await fetch(getApiBaseUrl(), {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload),
        });
        if (!response.ok) {
            alert("Помилка при додаванні рядка!");
            return;
        }
        addContainer.innerHTML = "";
        addModal.hidden = true;
        await refreshCurrentTable();
    });
}

// видалення виділеного рядка через DELETE
if (delete_btn) {
    delete_btn.addEventListener("click", async () => {
        if (selectedRowId === null) {
            alert("Оберіть рядок!");
            return;
        }
        const response = await fetch(`${getApiBaseUrl()}/${selectedRowId}`, {
            method: "DELETE",
        });
        if (!response.ok) {
            alert("Помилка при видаленні рядка!");
            return;
        }
        await refreshCurrentTable();
    });
}