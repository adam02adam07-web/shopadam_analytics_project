import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from sqlalchemy import create_engine

# 1. ПОДКЛЮЧЕНИЕ (Оставляем)
DB_URL = 'postgresql://postgres:adam02071727@localhost:5432/kreditanalytics_db'
engine = create_engine(DB_URL)

print("--- Данные берем напрямую из БД (уже заполненной через SQL) ---")

# 2. ВЫГРУЗКА ДАННЫХ ДЛЯ АНАЛИЗА
query = "SELECT c.*, l.loan_amount, l.loan_date, l.status FROM clients c JOIN loans l ON c.client_id = l.client_id"
df_ana = pd.read_sql(query, engine)
df_ana['loan_date'] = pd.to_datetime(df_ana['loan_date'])

# 3. ВИЗУАЛИЗАЦИЯ (Твой Этап 3)
sns.set_theme(style="darkgrid")
plt.figure(figsize=(15, 10))

# Линейный график
plt.subplot(2, 2, 1)
df_ana.set_index('loan_date').sort_index()['loan_amount'].resample('ME').sum().plot()
plt.title('Объемы выдачи кредитов по месяцам')

# Бар-чарт
plt.subplot(2, 2, 2)
df_ana.groupby('occupation')['loan_amount'].mean().sort_values().plot(kind='barh', color='coral')
plt.title('Средний размер кредита по профессиям')

# Пирог
plt.subplot(2, 2, 3)
df_ana['status'].value_counts().plot(kind='pie', autopct='%1.1f%%')
plt.title('Состояние портфеля')

# Гистограмма
plt.subplot(2, 2, 4)
sns.histplot(df_ana['age'], bins=15, kde=True, color='teal')
plt.title('Возраст заемщиков')

plt.tight_layout()
plt.show()