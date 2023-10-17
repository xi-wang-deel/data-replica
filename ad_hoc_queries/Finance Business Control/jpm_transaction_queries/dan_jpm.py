import pandas as pd


df1 = pd.read_csv('/Users/elijahevans/PycharmProjects/data/ad_hoc_queries/Finance Business Control/trading withdrawals - trading_tx w_ reference.csv')
df2 = pd.read_csv('/Users/elijahevans/PycharmProjects/data/ad_hoc_queries/Finance Business Control/profiles.csv')


merged = (df1.merge(df2, left_on='profile_email', right_on='EMAIL', how='left', indicator=True)
              .pipe(lambda x: x.query('_merge == "both"')))

# id_counts = merged.groupby(['COUNTRY', 'reference', 'provider'])['provider_ref'].nunique()
# id_counts = id_counts.reset_index()

# distinct_companies = merged['reference'].drop_duplicates()

merged_us_jpm = merged[ (merged['COUNTRY'] == 'US') & (merged['provider'] == 'jpmorgan') ]

pd.set_option('display.max_columns', None)
# print('Number of Rows:', len(merged.index), len(df1.index))
# print(id_counts)
# print(merged.head(10))

final = merged_us_jpm.head(10000)

final.to_csv('jpm_us_transactions_sample.csv', index=False, header=True)

# print(distinct_companies.head(100))
