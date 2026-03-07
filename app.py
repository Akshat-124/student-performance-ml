import streamlit as st
import pandas as pd
from sklearn.ensemble import RandomForestRegressor

# Load dataset
df = pd.read_csv("student-por.csv", sep=";")

# Remove duplicates
df = df.drop_duplicates()

# Title
st.title("Student Performance Prediction System")

# Show dataset
st.subheader("Student Dataset")
st.dataframe(df)

# Encode categorical columns
df_encoded = pd.get_dummies(df)

# Features and target
X = df_encoded.drop("G3", axis=1)
y = df_encoded["G3"]

# Train model
model = RandomForestRegressor(n_estimators=100, random_state=42)
model.fit(X, y)

st.subheader("Add New Student")

# Student input form
age = st.number_input("Age", 15, 25, 18)
studytime = st.slider("Study Time", 1, 4, 2)
absences = st.number_input("Absences", 0, 50, 5)
G1 = st.slider("First Exam Score", 0, 20, 10)
G2 = st.slider("Second Exam Score", 0, 20, 10)

# Prediction button
if st.button("Predict Performance"):

    new_student = X.iloc[0].copy()

    new_student["age"] = age
    new_student["studytime"] = studytime
    new_student["absences"] = absences
    new_student["G1"] = G1
    new_student["G2"] = G2

    prediction = model.predict([new_student])

    st.success(f"Predicted Final Score: {prediction[0]:.2f}")

    if prediction[0] >= 15:
        st.success("Performance: Excellent")
    elif prediction[0] >= 10:
        st.info("Performance: Average")
    else:
        st.error("Performance: Needs Improvement")