import pandas as pd
import calendar
from datetime import datetime

from dateutil.relativedelta import relativedelta


def is_payday(date, payment_cycle_scale):
    # We are using the logic of payday only for monthly cycle scale and payg.
    if not (payment_cycle_scale == 'monthly'):
        return False

    date_str = str(date)
    current_year, current_month, current_day = int(date_str[:4]), int(date_str[5:7]), int(date_str[8:10])
    current_date_weekday = calendar.weekday(current_year, current_month, current_day)

    current_month_last_day = calendar.monthrange(current_year, current_month)[1]
    current_month_last_day_weekday_number = calendar.weekday(current_year, current_month, current_month_last_day)

    # If the date is the last day of the month and not in the week end (current_weekday < 5)
    if current_day == current_month_last_day and current_date_weekday < 5:
        return True  # We consider it as a payday

    # If the date is the previous last day of the month and not in the week end (current_weekday < 5)
    # If it's anyday of the week except saturday, we consider this sunday as a PayDay.
    if current_day == current_month_last_day - 1 and current_date_weekday != 4:
        return True  # We consider it as a payday

    # If the date is the previous last day of the month and not in the week end (current_weekday < 5)
    if current_day == current_month_last_day - 2 and current_date_weekday < 5:
        return True  # We consider it as a payday

    # If the last day of the month is a Sunday and the current day is a Friday (sunday - 2) we return true
    if current_month_last_day_weekday_number == 6 and current_month_last_day - 2 == current_day:
        return True

    # If the last day of the month is a Sunday and the current day is a Thursday (sunday - 3) we return true
    if current_month_last_day_weekday_number == 6 and current_month_last_day - 3 == current_day:
        return True

    # If the last day of the month is a Sunday and the current day is a Thursday (sunday - 3) we return true
    if current_month_last_day_weekday_number == 6 and current_month_last_day - 4 == current_day:
        return True

    # If the last day of the month is a Saturday and the current day is a Friday (sunday - 1) we return true
    if current_month_last_day_weekday_number == 5 and current_month_last_day - 1 == current_day:
        return True

    # If the last day of the month is a Saturday and the current day is a Thursday (sunday - 2) we return true
    if current_month_last_day_weekday_number == 5 and current_month_last_day - 2 == current_day:
        return True

    # If the last day of the month is a Saturday and the current day is a Wednesday (sunday - 3) we return true
    if current_month_last_day_weekday_number == 5 and current_month_last_day - 3 == current_day:
        return True

    return False


def extract_payday(
        df,
        col_name_day,
        col_name_to_correct,
        payment_cycle_scale,
        date_start_training,
        date_forecast_tuple_end
):
    # Create a list with the 1st day of the month between date_start_training and date_forecast_tuple_end
    date_range = pd.date_range(start=date_start_training, end=date_forecast_tuple_end, freq='MS')
    df['is_payday'] = df[col_name_day].apply(lambda x: is_payday(x, payment_cycle_scale=payment_cycle_scale))
    df[col_name_day] = pd.to_datetime(df[col_name_day])

    list_df = []
    for start_of_month in date_range:
        start_of_month = start_of_month
        end_of_month = (start_of_month + pd.offsets.MonthEnd(0))
        df_current_month = df[(df[col_name_day] >= start_of_month) & (df[col_name_day] <= end_of_month)]
        df_current_month.loc[:, col_name_to_correct] = (
            df.apply(lambda x: 0.0 if x['is_payday'] is False else x[col_name_to_correct], axis=1)
        )
        list_df.append(df_current_month)

    return pd.concat(list_df, ignore_index=True)


def filter_and_replace_payday(
        df,
        col_name_day,
        col_name_to_correct,
        payment_cycle_scale,
        date_start_training,
        date_forecast_tuple_end
):
    date_range = pd.date_range(start=date_start_training, end=date_forecast_tuple_end, freq='MS')
    df['is_payday'] = df[col_name_day].apply(lambda x: is_payday(x, payment_cycle_scale=payment_cycle_scale))
    df[col_name_day] = pd.to_datetime(df[col_name_day])

    list_df = []
    for start_of_month in date_range:
        start_of_month = start_of_month
        end_of_month = (start_of_month + pd.offsets.MonthEnd(0))
        df_current_month = df[(df[col_name_day] >= start_of_month) & (df[col_name_day] <= end_of_month)]
        df_regular = df_current_month[df_current_month['is_payday'] is False]
        average_daily_amount_regular = df_regular[col_name_to_correct].mean()
        df_current_month.loc[:, col_name_to_correct] = (
            df.apply(lambda x: average_daily_amount_regular if x['is_payday'] else x[col_name_to_correct], axis=1)
        )
        list_df.append(df_current_month)

    return pd.concat(list_df, ignore_index=True)


def group_payin_per_month(df_payin_current):
    df_payin_current['created_month'] = (
            df_payin_current['created_day'].dt.floor('d') + pd.offsets.MonthEnd(0) - pd.offsets.MonthBegin(1)
    )
    df_payin_current = (
        df_payin_current[['created_month', 'sum_amount_usd', 'count_contract_id']]
        .groupby('created_month', as_index=False)
        .agg({'sum_amount_usd': 'sum', 'count_contract_id': 'sum'})
    )
    df_payin_current.rename(columns={'created_month': 'created_day'}, inplace=True)
    df_payin_current['created_day'] = pd.to_datetime(df_payin_current['created_day'])
    return df_payin_current


def group_due_current(df_due_current):
    df_due_current['created_month'] = (
            df_due_current['created_day'].dt.floor('d') + pd.offsets.MonthEnd(0) - pd.offsets.MonthBegin(1)
    )
    df_current_due_payments = (
        df_due_current[['created_month', 'count_contract_due_next_day', 'avg_payment_due_next_day']]
        .groupby('created_month', as_index=False)
        .agg({'count_contract_due_next_day': 'sum', 'avg_payment_due_next_day': 'mean'})
    )
    df_current_due_payments.rename(columns={'created_month': 'created_day'}, inplace=True)
    df_current_due_payments['created_day'] = pd.to_datetime(df_current_due_payments['created_day'])
    return df_current_due_payments


def set_payday_to_0(df, payment_cycle_scale):
    df['is_payday'] = df['ds'].apply(lambda x: is_payday(x, payment_cycle_scale))
    df['yhat_corrected'] = df.apply(lambda x: 0 if x['is_payday'] is True else x['yhat_corrected'], axis=1)
    df['sum_amount_usd'] = df.apply(lambda x: 0 if x['is_payday'] is True else x['sum_amount_usd'], axis=1)
    return df


def split_train_and_test(df_payin_current, date_forecast_lower_bound, date_forecast_upper_bound):
    df_train = df_payin_current[df_payin_current['created_day'] < date_forecast_lower_bound]
    df_test = df_payin_current[(df_payin_current['created_day'] >= date_forecast_lower_bound) & (
                df_payin_current['created_day'] <= date_forecast_upper_bound)]  # noqa E501
    return df_train, df_test


def days_between(d1, d2):
    d1 = datetime.strptime(d1, "%Y-%m-%d")
    d2 = datetime.strptime(d2, "%Y-%m-%d")
    return abs((d2 - d1).days)


def p05(x):
    return x.quantile(0.05)


def p10(x):
    return x.quantile(0.10)


def define_list_date_forecast_dynamic(is_dynamic_date_defintion, list_date_forecast_interval):
    if is_dynamic_date_defintion:
        today = datetime.today().replace(day=1)
        generated_tuples = [
            (today - relativedelta(months=1), today),
            (today, today + relativedelta(months=1)),
            (today + relativedelta(months=1), today + relativedelta(months=2)),
        ]
        generated_tuples_formated = [(start.strftime('%Y-%m-%d'),
                                      end.strftime('%Y-%m-%d'))
                                     for start, end in generated_tuples]
        return generated_tuples_formated
    else:
        return list_date_forecast_interval
