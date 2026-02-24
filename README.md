# ДЗ «ER» — Схема БД и требования

## Логическая модель БД (plantuml)

![Логическая модель БД](logical_model.png)

---

**Физическая модель БД**

![Физическая модель БД](physical_model.png)

---

## Функциональные требования (по модели данных)

1. Каждый **заказ** (`order`) принадлежит ровно одному **клиенту** (`client`).
2. Каждый **заказ** связан ровно с одним **счётом** клиента (`account`) и одним **отделением** (`branch`).
3. Каждый **заказ** имеет ровно один текущий **статус заказа** (`order_status`), выбранный из справочника.
4. По одному **заказу** может быть **0 или много** **уведомлений** (`notification`), т.к. `notification.order_id` допускает `NULL`.
5. Каждое **уведомление** имеет ровно одного **получателя** (`app_user`) и ровно один **статус уведомления** (`notification_status`).
6. В системе есть общая сущность **пользователь** (`app_user`), которая может быть либо **клиентом**, либо **сотрудником** (ровно один из `client_id`/`employee_id` заполнен).
7. У одного **клиента** может быть **0 или много** **счётов** (`account`) и **0 или много** **заказов** (`order`).
8. В одном **отделении** может быть **0 или много** **сотрудников** (`employee`); у сотрудника — ровно одно отделение.
9. У **отделения** может быть указан **руководитель** (FK `branch.manager_employee_id` → `employee.employee_id`).
10. Для каждого **заказа** может вестись **история смены статусов** (`order_status_history`): 0 или много записей на один заказ.
11. Запись истории статуса может содержать, кто изменил статус (`changed_by_user_id`), и данные отмены (если переход был в «Отменён»): `cancellation_reason`, `cancellation_initiator_user_id`.
12. По **заказу** может быть заведена **заявка на перевозку** (`transport_request`): 0 или много (в зависимости от бизнес-процесса).
13. Для одной **заявки на перевозку** может существовать **0 или 1** запись **инкассации** (`collection`) (ограничение задаётся бизнес-правилом).
14. **Инкассация** имеет **статус инкассации** из справочника (`collection_status`) и содержит **сумму инкассации** (`collection_amount`).

<br><br>

## Расширение до сценария ПВЗ (заказ любых товаров с выдачей в отделении)

Чтобы поддержать «заказ товаров» (как в маркетплейсах) поверх текущей модели, понадобится отделить *заказ как бизнес-сущность* от *строк заказа* и добавить каталог товаров и сущности логистики до/в отделение.

Минимальный набор изменений:
- В сущность заказа добавить признак типа заказа (например: «денежный»/«товарный») и поля для товарного заказа: сумма товаров, скидка, итог к оплате, способ оплаты, статус оплаты, дата/время оплаты (когда оплачено).
- Добавить каталог товаров: SKU/артикул, наименование, описание, штрихкод, габариты, вес, признак активности; при необходимости — категории и историю цен.
- Добавить строки заказа (позиции): ссылка на заказ и товар, количество, цена на момент покупки, сумма по строке, статус строки при частичной отмене/возврате.
- Добавить логистику и хранение в отделении (ПВЗ): привязка доставки/посылки к заказу, трек-номер, откуда едет, ПВЗ, план/факт прибытия, срок хранения, факт выдачи, кто выдал.
- Расширить статусы заказа под товарный жизненный цикл (например: «оплачен», «в пути», «прибыл в ПВЗ», «готов к выдаче», «выдан», «возврат запрошен», «возвращён», «истёк срок хранения») и вести историю смены статусов.

Дополнительно (по необходимости): сущности возвратов, витрина поставщиков/складов, резервирование остатков и отдельный учёт наличия по позициям, если нужно показывать наличие.


## Описание таблиц

<table>
  <tr><th colspan=4>client</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>client_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор клиента.</td></tr>
  <tr><td>last_name</td><td>TEXT</td><td>NULL</td><td>Фамилия клиента.</td></tr>
  <tr><td>first_name</td><td>TEXT</td><td>NULL</td><td>Имя клиента.</td></tr>
  <tr><td>middle_name</td><td>TEXT</td><td>NULL</td><td>Отчество клиента.</td></tr>
  <tr><td>phone</td><td>TEXT</td><td>NULL</td><td>Телефон клиента.</td></tr>
  <tr><td>email</td><td>TEXT</td><td>NULL</td><td>Email клиента.</td></tr>
  <tr><td>created_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время создания записи клиента.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>branch</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>branch_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор отделения.</td></tr>
  <tr><td>address</td><td>TEXT</td><td>NOT NULL</td><td>Адрес отделения.</td></tr>
  <tr><td>phone</td><td>TEXT</td><td>NULL</td><td>Телефон отделения.</td></tr>
  <tr><td>work_hours</td><td>TEXT</td><td>NULL</td><td>Режим работы отделения.</td></tr>
  <tr><td>manager_employee_id</td><td>INT</td><td>NULL, FK -&gt; employee(employee_id)</td><td>Руководитель отделения (сотрудник) или NULL.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>employee</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>employee_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор сотрудника.</td></tr>
  <tr><td>branch_id</td><td>INT</td><td>NOT NULL, FK -&gt; branch(branch_id)</td><td>Отделение, в котором работает сотрудник.</td></tr>
  <tr><td>full_name</td><td>TEXT</td><td>NOT NULL</td><td>ФИО сотрудника.</td></tr>
  <tr><td>work_email</td><td>TEXT</td><td>NULL</td><td>Рабочий email сотрудника.</td></tr>
  <tr><td>work_phone</td><td>TEXT</td><td>NULL</td><td>Рабочий телефон сотрудника.</td></tr>
  <tr><td>position</td><td>TEXT</td><td>NULL</td><td>Должность сотрудника.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>account</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>account_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор счёта.</td></tr>
  <tr><td>client_id</td><td>INT</td><td>NOT NULL, FK -&gt; client(client_id)</td><td>Владелец счёта (клиент).</td></tr>
  <tr><td>account_number</td><td>TEXT</td><td>NOT NULL</td><td>Номер счёта.</td></tr>
  <tr><td>account_type</td><td>TEXT</td><td>NULL</td><td>Тип счёта (справочник/значения домена на уровне приложения).</td></tr>
  <tr><td>currency</td><td>TEXT</td><td>NULL</td><td>Валюта счёта.</td></tr>
  <tr><td>balance</td><td>DECIMAL(18,2)</td><td>NOT NULL</td><td>Текущий баланс счёта.</td></tr>
  <tr><td>opened_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время открытия счёта.</td></tr>
  <tr><td>closed_at</td><td>DATETIME</td><td>NULL</td><td>Дата/время закрытия счёта или NULL.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>app_user</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>user_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор пользователя.</td></tr>
  <tr><td>user_type</td><td>NVARCHAR(20)</td><td>NOT NULL</td><td>Тип пользователя.</td></tr>
  <tr><td>client_id</td><td>INT</td><td>NULL, FK -&gt; client(client_id)</td><td>Ссылка на клиента (если user_type = CLIENT), иначе NULL.</td></tr>
  <tr><td>employee_id</td><td>INT</td><td>NULL, FK -&gt; employee(employee_id)</td><td>Ссылка на сотрудника (если user_type = EMPLOYEE), иначе NULL.</td></tr>
  <tr><td>created_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время создания пользователя.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>order_status</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>order_status_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор статуса заказа.</td></tr>
  <tr><td>code</td><td>NVARCHAR(50)</td><td>NOT NULL</td><td>Код статуса (например: CREATED, READY_TO_ISSUE, CANCELLED).</td></tr>
  <tr><td>name</td><td>NVARCHAR(100)</td><td>NOT NULL</td><td>Человекочитаемое название статуса.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>order</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>order_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор заказа.</td></tr>
  <tr><td>client_id</td><td>INT</td><td>NOT NULL, FK -&gt; client(client_id)</td><td>Клиент, оформивший заказ.</td></tr>
  <tr><td>account_id</td><td>INT</td><td>NOT NULL, FK -&gt; account(account_id)</td><td>Счёт клиента, с которого списываются средства.</td></tr>
  <tr><td>branch_id</td><td>INT</td><td>NOT NULL, FK -&gt; branch(branch_id)</td><td>Отделение выдачи.</td></tr>
  <tr><td>order_status_id</td><td>INT</td><td>NOT NULL, FK -&gt; order_status(order_status_id)</td><td>Текущий статус заказа.</td></tr>
  <tr><td>amount</td><td>DECIMAL(18,2)</td><td>NOT NULL</td><td>Сумма заказа.</td></tr>
  <tr><td>commission</td><td>DECIMAL(18,2)</td><td>NOT NULL</td><td>Комиссия.</td></tr>
  <tr><td>planned_receipt_date</td><td>DATE</td><td>NULL</td><td>Плановая дата получения наличных в отделении.</td></tr>
  <tr><td>actual_issue_date</td><td>DATE</td><td>NULL</td><td>Фактическая дата выдачи наличных.</td></tr>
  <tr><td>created_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время создания заказа.</td></tr>
  <tr><td>updated_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время последнего обновления заказа.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>order_status_history</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>history_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор записи истории.</td></tr>
  <tr><td>order_id</td><td>INT</td><td>NOT NULL, FK -&gt; order(order_id)</td><td>Заказ, к которому относится запись.</td></tr>
  <tr><td>order_status_id</td><td>INT</td><td>NOT NULL, FK -&gt; order_status(order_status_id)</td><td>Статус, в который переведён заказ.</td></tr>
  <tr><td>changed_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время изменения статуса.</td></tr>
  <tr><td>changed_by_user_id</td><td>INT</td><td>NULL, FK -&gt; app_user(user_id)</td><td>Кто изменил статус (пользователь) или NULL.</td></tr>
  <tr><td>comment</td><td>TEXT</td><td>NULL</td><td>Комментарий к смене статуса.</td></tr>
  <tr><td>cancellation_reason</td><td>TEXT</td><td>NULL</td><td>Причина отмены (заполняется при переходе в статус CANCELLED).</td></tr>
  <tr><td>cancellation_initiator_user_id</td><td>INT</td><td>NULL, FK -&gt; app_user(user_id)</td><td>Инициатор отмены (пользователь) или NULL.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>transport_request</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>transport_request_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор заявки на перевозку.</td></tr>
  <tr><td>order_id</td><td>INT</td><td>NOT NULL, FK -&gt; order(order_id)</td><td>Заказ, для которого выполняется перевозка.</td></tr>
  <tr><td>amount</td><td>DECIMAL(18,2)</td><td>NOT NULL</td><td>Сумма перевозки (сколько везут).</td></tr>
  <tr><td>planned_delivery_date</td><td>DATE</td><td>NULL</td><td>Плановая дата доставки.</td></tr>
  <tr><td>status</td><td>TEXT</td><td>NULL</td><td>Текущий статус заявки на перевозку (можно выделить справочник при необходимости).</td></tr>
  <tr><td>created_at</td><td>DATETIME</td><td>NOT NULL</td><td>Дата/время создания заявки.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>collection_status</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>collection_status_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор статуса инкассации.</td></tr>
  <tr><td>code</td><td>NVARCHAR(50)</td><td>NOT NULL</td><td>Код статуса.</td></tr>
  <tr><td>name</td><td>NVARCHAR(100)</td><td>NOT NULL</td><td>Название статуса.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>collection</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>collection_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор инкассации.</td></tr>
  <tr><td>transport_request_id</td><td>INT</td><td>NOT NULL, FK -&gt; transport_request(transport_request_id)</td><td>Заявка на перевозку (один-к-нулю/одному).</td></tr>
  <tr><td>branch_id</td><td>INT</td><td>NOT NULL, FK -&gt; branch(branch_id)</td><td>Отделение, куда доставляют наличные.</td></tr>
  <tr><td>collection_status_id</td><td>INT</td><td>NOT NULL, FK -&gt; collection_status(collection_status_id)</td><td>Статус инкассации.</td></tr>
  <tr><td>collection_amount</td><td>DECIMAL(18,2)</td><td>NOT NULL</td><td>Сумма инкассации.</td></tr>
  <tr><td>delivery_date</td><td>DATE</td><td>NULL</td><td>Фактическая дата доставки.</td></tr>
  <tr><td>collector</td><td>TEXT</td><td>NULL</td><td>Инкассатор (ФИО/идентификатор) или NULL.</td></tr>
  <tr><td>confirmed_at</td><td>DATETIME</td><td>NULL</td><td>Дата/время подтверждения получения или NULL.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>notification_status</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>notification_status_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор статуса уведомления.</td></tr>
  <tr><td>code</td><td>NVARCHAR(50)</td><td>NOT NULL</td><td>Код статуса (например: CREATED, SENT, FAILED).</td></tr>
  <tr><td>name</td><td>NVARCHAR(100)</td><td>NOT NULL</td><td>Название статуса.</td></tr>
</table>

<br><br><br>

<table>
  <tr><th colspan=4>notification</th></tr>
  <tr>
    <th align=left valign=middle>Имя атрибута</th>
    <th align=left valign=middle>Тип атрибута</th>
    <th align=left valign=middle>Ограничение</th>
    <th align=left valign=middle>Описание атрибута</th>
  </tr>
  <tr><td>notification_id</td><td>INT</td><td>PRIMARY KEY</td><td>Идентификатор уведомления.</td></tr>
  <tr><td>order_id</td><td>INT</td><td>NULL, FK -&gt; order(order_id)</td><td>Заказ, к которому относится уведомление, или NULL (общее уведомление).</td></tr>
  <tr><td>recipient_user_id</td><td>INT</td><td>NOT NULL, FK -&gt; app_user(user_id)</td><td>Получатель уведомления (пользователь).</td></tr>
  <tr><td>notification_status_id</td><td>INT</td><td>NOT NULL, FK -&gt; notification_status(notification_status_id)</td><td>Статус уведомления.</td></tr>
  <tr><td>channel</td><td>TEXT</td><td>NULL</td><td>Канал отправки (например: sms/email/push).</td></tr>
  <tr><td>body</td><td>TEXT</td><td>NULL</td><td>Текст уведомления.</td></tr>
  <tr><td>sent_at</td><td>DATETIME</td><td>NULL</td><td>Дата/время отправки или NULL.</td></tr>
</table>
