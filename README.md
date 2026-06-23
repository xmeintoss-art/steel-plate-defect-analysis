 # Steel Plate Defect Analysis
A data analytics project on steel plate surface defects — covers data cleaning, exploratory analysis, SQL queries, Random Forest classification, and a Power BI dashboard, with metallurgical reasoning behind every finding.

## Problem Statement
Steel plates are manufactured through a metal forming process called rolling, where a bloom or billet — formed by continuous casting of molten steel — is progressively compressed into flat plates.
During this process, various surface defects can form due to inconsistencies in temperature, pressure, roller alignment, or material composition. If left undetected, these defects can trigger crack propagation, ultimately leading to fracture or catastrophic structural failure — especially critical in applications like shipbuilding, construction, and pressure vessels.
Manual inspection of these defects is not practical at industrial scale. Many defects are physically small, some are sub-surface, and human inspection introduces fatigue-driven errors that are unacceptable in safety-critical manufacturing.
A data-driven approach addresses all of this — it removes subjectivity, scales effortlessly across thousands of plates, and delivers consistent, repeatable classification with measurable accuracy.

## Dataset Overview
Source: UCI Machine Learning Repository (accessed via Kaggle)
Size: 1,941 rows × 34 columns (27 feature columns + 7 binary defect label columns)
Target Variable: 7 surface defect types — Pastry, Z_Scratch, K_Scratch, Stains, Dirtiness, Bumps, Other_Faults
Data Quality: No null values, no duplicate rows, all columns in correct data types — minimal preprocessing required
Class Imbalance: Dataset is significantly imbalanced. Other_Faults dominates (~21:1 ratio against Pastry), which directly influenced model performance in the classification phase

## Tech Stack
| Tool | Purpose |
|------|---------|
| Python (Pandas, NumPy, Matplotlib, Seaborn) | Data cleaning, EDA, and visualizations |
| Scikit-learn | Random Forest classification and model evaluation |
| MySQL | Structured querying and pattern extraction via SQL |
| Power BI | Interactive 3-page dashboard for business-ready reporting |
| Jupyter Notebook / VS Code | Development environment for Python workflow |

## Project Phases & Key Findings
### Phase 0 — Project Setup
Initialized folder structure, imported all required libraries 
(Pandas, NumPy, Matplotlib, Seaborn, Scikit-learn) and loaded the dataset.

### Phase 1 — Hypothesis Formation
Before touching the data, three hypotheses were formed based on 
metallurgical reasoning:

- **Pixel Intensity** will differentiate defects — deep scratches and 
surface blisters reflect light differently
- **Orientation** will separate linear defects (Z/K Scratch) from 
spread defects (Pastry, Bumps)
- **Area-based features** will matter — scratches have elongated geometry, 
bumps are more compact
- **Most frequent defect** expected to be Z_Scratch or K_Scratch, 
as these commonly form during the rolling process

**Hypothesis Outcome:**
- ✅ Pixel area, orientation, and surface correlation — all confirmed 
as significant features
- ❌ Frequency assumption rejected — Other_Faults was the dominant class, 
not Z/K Scratch — an honest finding that shaped the rest of the analysis

### Phase 2 — Data Cleaning & Preprocessing
- Verified data types across all 34 columns — no type mismatches found
- The 7 defect labels were originally stored as **binary columns** 
(1 = defect present, 0 = absent)
- Created a unified `defect_type` column using a `lambda` function 
applied across the 7 binary columns
- Confirmed **zero multi-defect rows** — every steel plate carries 
exactly one defect type
- Confirmed **zero null values** across the entire dataset
- Identified significant **class imbalance** — Other_Faults dominates, 
Pastry is the rarest class (~21:1 ratio)

### Phase 3 — Exploratory Data Analysis (EDA)
- **Bar Chart:** Revealed severe class imbalance — Other_Faults vs Pastry 
at ~21:1 ratio, directly flagged as a challenge for classification

- **Correlation Heatmap:** Strong correlation found between perimeter-based 
features and pixel area — expected, as larger defects naturally occupy 
more perimeter and area on the plate surface

- **Box Plot:** K_Scratch showed distinct spread in thickness and pixel 
features — consistent with its nature as a **rolling-direction defect**, 
forming longitudinally along the plate during the rolling process

- **Pareto Chart:** Other_Faults, Bumps, and K_Scratch together account 
for ~80% of all defect occurrences — confirming the **vital few vs trivial 
many** principle; quality control efforts should prioritize these three

### Phase 4 — SQL Analysis (MySQL)
Loaded the dataset into MySQL and ran 9 structured queries to extract 
patterns that Python alone couldn't highlight cleanly.

**Key Findings:**
- **Defect Frequency:** Other_Faults confirmed as the most frequent defect, 
Pastry the rarest — consistent with EDA findings

- **Thickness Analysis:** K_Scratch was found capped at 80mm maximum 
thickness — metallurgically consistent, as longitudinal rolling-direction 
scratches are more likely to form on thinner plates under higher 
rolling pressure

- **Luminosity by Defect:** Stains recorded the highest average luminosity 
among all defect types — expected, as stains arise from surface oxide 
formation or chemical residue rather than physical deformation, 
giving them a brighter surface appearance

- **Pixel Area Analysis:** K_Scratch dominated in the large pixel area 
segment — again consistent with its linear, elongated morphology 
along the rolling direction

- **Percentage Share:** Calculated defect-wise percentage contribution 
using subqueries, confirming Other_Faults alone accounts for the 
majority share of all defects

### Phase 5 — Machine Learning (Random Forest Classifier)
- **Model:** Random Forest — chosen for its ability to handle class 
imbalance better than simpler models, and for providing 
**feature importance scores** directly without extra steps

- **Accuracy:** 78% on the test set

- **Top Features:**
  - `LogOfAreas` — the most influential feature, metallurgically sound 
  as defect area directly reflects the physical size and spread 
  of the fault on the plate surface
  - `Length_of_Conveyer` and `Steel_Plate_Thickness` followed as 
  next most important features

- **Best Classified Defects:**
  - Stains (F1: 0.96) and K_Scratch (F1: 0.94) — distinct surface 
  signatures made them easiest to separate
  - Z_Scratch achieved a perfect **Precision of 1.0** — no false 
  positives at all

- **Hardest to Classify:**
  - Pastry (F1: 0.53) — limited training examples due to class 
  imbalance made it the weakest performer

- **Balanced Model Experiment:** Tested `class_weight='balanced'` 
to improve minority class performance — Pastry F1 dropped further 
to 0.49 from 0.53, so the **baseline model was retained**

### Phase 6 — Power BI Dashboard (3 Pages)

**Page 1 — What (Defect Overview)**
- KPI cards: Total steel plates, total defect types, most prominent defect
- Bar chart showing defect frequency distribution
- Defect type classification breakdown
- Designed to give a quick executive-level summary of the dataset

**Page 2 — Why (Feature Analysis)**
- Box & Whisker plot showing feature spread across defect types
- Bar chart comparing average feature values per defect
- Scatter plot exploring relationship between key features
- Slicer for interactive defect-type filtering
- Mirrors EDA findings in an interactive, business-ready format

**Page 3 — ML Insights**
- Feature importance bar chart (Top 10 features by importance score)
- Classification report table (Precision, Recall, F1 per defect type)
- Confusion matrix (Actual vs Predicted) — melted format imported via CSV
- All key measures written explicitly in DAX:
  - `Model Accuracy` — calculated as a dedicated measure using `DIVIDE`
  - `COUNTROWS` used over implicit `COUNT` for row aggregation
  - Explicit measures preferred throughout over implicit aggregation 
  for portfolio credibility and interview defensibility

  ## How to Run the Project

1. **Clone the repository**
```bash
git clone https://github.com/xmeintoss-art/steel-plate-defect-analysis.git
```

2. **Install required libraries**
```bash
pip install pandas numpy matplotlib seaborn scikit-learn
```

3. **Download the dataset**
   - Download from [Kaggle — Steel Plates Faults Dataset](https://www.kaggle.com/datasets/uciml/steel-plates-faults)
   - Place it inside the `Data/` folder

4. **Run the notebooks in order**
   - `Notebooks/steel_plate_EDA.ipynb` — Data cleaning & EDA
   - `Notebooks/steel_plate_ML.ipynb` — Random Forest classification

5. **SQL Queries**
   - Open MySQL Workbench
   - Run the queries from `SQL/` folder in order

6. **Power BI Dashboard**
   - Open `Dashboard/Steel_Defect_Analysis.pbix` in Power BI Desktop

   ## Key Learnings

- **Industrial context matters in data:** Length of Conveyer ranked as 
a top feature — a reminder that in manufacturing datasets, process 
parameters are as influential as physical defect properties. 
The longer the conveyer, the more exposure to vibration and misalignment, 
contributing to Other_Faults

- **Domain knowledge is a multiplier:** Being able to explain *why* 
K_Scratch is capped at 80mm thickness, or why Stains have higher 
luminosity, made the analysis deeper than just running models. 
Metallurgical reasoning turned numbers into insights

- **Class imbalance is a real problem:** Pastry had the worst F1 score 
not because the model was bad, but because it had very few training 
examples. Even `class_weight='balanced'` made it worse — teaching 
that fixing imbalance is not always straightforward

- **Hypothesis can be wrong and that's okay:** Expected Z/K Scratch 
to be the most frequent defect based on metallurgical intuition — 
Other_Faults dominated instead. Honest analysis means following 
the data, not confirming assumptions