#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Sat Aug 22 19:21:15 2026

@author: aurelius_01
"""



import pandas as pd
from datetime import datetime 
import numpy as np

import warnings
warnings.filterwarnings('ignore')

import os  

df = pd.read_csv(r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset/product_category_name_translation.csv')


df.shape        # row/column count
df.head()       # sample rows
df.info()       # column names + inferred dtypes
df.isnull().sum()   # nulls per column
df.nunique()    # unique value counts — helps spot keys


# xx = df[['geolocation_lat','geolocation_lng','geolocation_city']].drop_duplicates().reset_index(drop = True)




# folder = r"/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset"

# dfs = {
#     os.path.splitext(file)[0]: pd.read_csv(os.path.join(folder, file))
#     for file in os.listdir(folder)
#     if file.lower().endswith(".csv")

# }



folder = r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset'

dfs = {}
summary = []


for file in os.listdir(folder):
    print(file)
    if file.startswith("olist_") and file.endswith(".csv"):
        key = file[len("olist_"):-len("_dataset.csv")]
        checkdf = pd.read_csv(os.path.join(folder, file))
        dfs[key] = checkdf
        
        for col in checkdf.columns:
            summary.append({
                "File": key,
                "Column": col,
                "Dtype": checkdf[col].dtype,
                "Non-Null Count": checkdf[col].notna().sum(),
                "Null Count": checkdf[col].isna().sum(),
                "Unique Count": checkdf[col].nunique()
            })
            
            
    if file.startswith("product_") and file.endswith(".csv"):
        key = file[len("product_"):-len(".csv")]
        checkdf = pd.read_csv(os.path.join(folder, file))
        dfs[key] = checkdf
        
        for col in checkdf.columns:
            summary.append({
                "File": key,
                "Column": col,
                "Dtype": checkdf[col].dtype,
                "Non-Null Count": checkdf[col].notna().sum(),
                "Null Count": checkdf[col].isna().sum(),
                "Unique Count": checkdf[col].nunique()
            })

summary_df = pd.DataFrame(summary)
    

common_columns = (summary_df.groupby("Column")["File"].agg(list).reset_index().rename(columns={"File": "Tables_present"}))

# common_columns


dtype_summary = summary_df[['Column','Dtype']].drop_duplicates().reset_index(drop = True)


shared = common_columns[common_columns["Tables_present"].apply(len) > 1]


# summary_df.to_excel()
# common_columns.to_excel(r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset/summaries/common_columns.xlsx')
# dtype_summary.to_excel(r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset/summaries/common_columns.xlsx')



final_path = r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset/summaries/summary_df.xlsx'

summary_df.to_excel(final_path,sheet_name='Columns Summary')


startrow = 0
with pd.ExcelWriter(final_path,mode = 'a',if_sheet_exists='replace',engine = "openpyxl") as writer:
#     for df in dfs:
    # mainpl.to_excel(writer, sheet_name='TS',engine="xlsxwriter", startrow=startrow)
    # results_df_points.to_excel(writer, sheet_name='Points Summary',engine="xlsxwriter", startrow=startrow)
    common_columns.to_excel(writer, sheet_name='Common Col Summary',engine="xlsxwriter", startrow=startrow)    
    dtype_summary.to_excel(writer, sheet_name='Dtype Col Summary',engine="xlsxwriter", startrow=startrow)    
    shared.to_excel(writer, sheet_name='shared Col Summary',engine="xlsxwriter", startrow=startrow)    
    
    
    