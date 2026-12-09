# 🧠 Predicting Hospital Readmission with a Decision Tree

**Question:** can we predict whether a diabetic patient will be readmitted to hospital, using information about their stay?

This folder contains a predictive model built on the UCI Clinical Diabetes dataset (`diabetic_data.csv`).

**Files**
- [`diabetes_readmission_tree.py`](diabetes_readmission_tree.py): the model, from loading data to evaluation
- [`feature_selection_guide.md`](feature_selection_guide.md): the criteria and methods for choosing model features

---

## 🧪 Preprocessing workflow

- **Interval midpoint imputation:** converted text age brackets (e.g. `[40-50)`) into numeric midpoints (`45`) so the decision tree can compare them mathematically.
- **Missing data handling:** dropped rows where the age mapping failed, which prevents scikit-learn errors.
- **Binary target:** turned the three-value `readmitted` column into `1` (readmitted) and `0` (not readmitted).
- **Feature selection:** 9 numeric features describing the hospital stay: age, time in hospital, lab procedures, procedures, medications, outpatient / emergency / inpatient visits, and number of diagnoses.

## ⚙️ Model

| Setting | Value | Why |
|---|---|---|
| Algorithm | `DecisionTreeClassifier` | Easy to explain; shows which features matter most |
| `max_depth` | 5 | Limits complexity to reduce overfitting |
| `class_weight` | `"balanced"` | Readmissions are the minority class; this stops the model ignoring them |
| Train / test split | 80% / 20%, `random_state=42` | Repeatable results |

## 📊 Evaluation

The script prints:

1. **Accuracy:** overall percentage of correct predictions.
2. **Confusion matrix:** counts of true and false positives and negatives.
3. **Classification report:** precision, recall and F1-score for each class.
   - **Precision:** of all patients flagged as readmitted, how many actually were?
   - **Recall:** of all patients actually readmitted, how many did the model catch?
   - **F1-score:** the balance between precision and recall.
4. **Feature importances:** which factors drive the predictions most.

## 🚀 How to run

```bash
# install the libraries
pip install pandas scikit-learn

# put diabetic_data.csv in this folder, then run:
python diabetes_readmission_tree.py
```

The dataset is the [Diabetes 130-US Hospitals dataset](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008) from the UCI Machine Learning Repository.
