import pandas as pd
import pickle
import glob
import os

from datetime import datetime

from neuralprophet import NeuralProphet, set_log_level
from neuralprophet import set_random_seed

from ml.contractors_withdrawal_forecast.utils.aws.aws_client_utils import AwsClientUtils
from ml.contractors_withdrawal_forecast.utils.os.os_utils import OsUtils
from ml.contractors_withdrawal_forecast.config_construct import ConfigConstruct
from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger
from ml.contractors_withdrawal_forecast.data_operations.data_operations_utils import (
    days_between,
    set_payday_to_0,
    is_payday
)


class ContractorsForecastModel(ConfigConstruct):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)

        self.logger = get_logger()

        # Set the random seed for model training
        set_random_seed(0)
        set_log_level('ERROR')

        # Create output directory
        self.__create_output_directory()

        # AWS client to handle S3 requests
        self.aws_client = AwsClientUtils()

        # Local Directory where the models will be stored
        self.relative_model_path = "model"

    def set_exec_params(self, exec_param: dict):
        self.required_agg = exec_param['required_agg']
        self.agg_column = exec_param['agg_column']
        self.agg_column_force_run = exec_param['agg_column_force_run']

    def __create_output_directory(self):
        self.logger.info(' -- Start of __create_output_directory')
        [
            os.makedirs(current_file_path_value, exist_ok=True)
            for _, current_file_path_value in self.output_path_list.items()
        ]

        if self.flush_output:
            for _, current_file_path_value in self.output_path_list.items():
                files = glob.glob(os.path.join(current_file_path_value, '*'))
                for f in files:
                    os.remove(f)

    def __exctract_yhat(self, forecasts, size):
        self.logger.info(' -- Start of __extract_yhat')
        columns = forecasts.columns[3:]
        newframe = forecasts[['ds', 'yhat1']].iloc[-size:].copy()
        for col in columns:
            if 'yhat' in col:
                newframe['yhat1'] = newframe['yhat1'].fillna(forecasts[col])
        return newframe

    def __get_model_from_s3(
            self, model_name: str, s3_models_path: str, model_destination_path: str
    ) -> None:
        """
        Retrieves the ML model from S3 and store it locally to be used by
        Infer processes.

        Args:
            model_name: The machine learning model file name
            s3_models_path: The machine learning models remote S3 path
            model_destination_path: The destination of the ML model on
                                    local machine.

        Returns:
            None
        """
        s3_models_path = f"{s3_models_path}/{model_name}.pkl"
        self.logger.info(f'Model path: {s3_models_path}')
        self.logger.info(f'Model destination: {model_destination_path}')

        self.aws_client.from_S3_to_local(
            s3_file_path=s3_models_path,
            folder=model_destination_path
        )
        self.logger.info('Model loaded from s3')

    def cleanup_temp_files(self):
        """
        Cleanup model files stored locally

        Returns:
            None
        """
        OsUtils.remove(self.relative_model_path)

    def infer_neural_prophet_payday(
            self,
            df_payin_current,
            model_name,
            s3_models_path: str = None
    ):
        self.logger.info(' -- Start of infer_neural_prophet_payday')

        if s3_models_path:
            self.__get_model_from_s3(
                model_name=model_name,
                s3_models_path=s3_models_path,
                model_destination_path=self.relative_model_path
            )

        # Read the model pickle
        with open(f"{self.relative_model_path}/{model_name}.pkl", "rb") as f:
            model = pickle.load(f)

        if s3_models_path:
            self.logger.info(f'Clean model from local on path {self.relative_model_path}/{model_name}.pkl')
            OsUtils.remove_file(path=f"{self.relative_model_path}/{model_name}.pkl")

        # Create a dataframe fitting NeuralProphet requirements
        df_pre = pd.DataFrame({'ds': df_payin_current['created_day'], 'y': df_payin_current[self.target_column]})

        # Create the dataframe that will receive the forecast
        df_future = model.make_future_dataframe(df_pre, periods=1)

        # Forecast
        df_forecast = model.predict(df_future)

        # Correct the forecast to set to 0 negative forecasts
        df_forecast = self.__exctract_yhat(df_forecast, 1)
        df_forecast['yhat'] = df_forecast['yhat1']
        return df_forecast

    # Function to infer from previously trained NeuralProphet model
    def infer_neural_prophet_milestone(
            self,
            df_payin_current,
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            model_name,
            s3_models_path: str = None
    ):
        self.logger.info(' -- Start of infer_neural_prophet_milestone')

        if s3_models_path:
            self.__get_model_from_s3(
                model_name=model_name,
                s3_models_path=s3_models_path,
                model_destination_path=self.relative_model_path
            )

        # Read the model pickle
        with open(f"{self.relative_model_path}/{model_name}.pkl", "rb") as f:
            model = pickle.load(f)

        if s3_models_path:
            self.logger.info(f'Clean model from local on path {self.relative_model_path}/{model_name}.pkl')
            OsUtils.remove_file(path=f"{self.relative_model_path}/{model_name}.pkl")

        # Create a dataframe fitting NeuralProphet requirements
        df_pre = pd.DataFrame({'ds': df_payin_current['created_day'], 'y': df_payin_current[self.target_column]})

        # Compute the number of days to forecast
        number_days_forecast_period = days_between(date_forecast_lower_bound, date_forecast_upper_bound)

        # Create the dataframe that will receive the forecast
        df_future = model.make_future_dataframe(df_pre, periods=number_days_forecast_period)
        df_future = pd.concat([df_pre, df_future]).drop_duplicates(subset=['ds'])

        # Forecast
        df_forecast = model.predict(df_future)

        # Correct the forecast to set to 0 negative forecasts
        df_forecast = self.__exctract_yhat(df_forecast, number_days_forecast_period)
        df_forecast['yhat'] = df_forecast['yhat1']
        return df_forecast

    def train_neural_prophet_payday(self, df_train, display_plot):
        self.logger.info(' -- Start of train_neural_prophet_payday')
        # Prepare the data
        df_fit = pd.DataFrame({'ds': df_train['created_day'], 'y': df_train[self.target_column]})

        # Create and fit the model
        model = NeuralProphet(
            n_forecasts=1,
            n_changepoints=3,
        )
        model.fit(df_fit, freq='M', early_stopping=True)

        if display_plot:
            model.set_plotting_backend("plotly-static")
            model.plot_parameters()

        self.logger.info('Model trained.')
        return model

    def fit_neural_prophet_milestone(self,
                                     df_payin,
                                     date_forecast_interval_tuple,
                                     display_plot=True):
        self.logger.info(' -- Start of fit_neural_prophet_milestone')
        # Prepare the data
        df_fit = pd.DataFrame({'ds': df_payin['created_day'], 'y': df_payin[self.target_column]})

        number_days_forecast_period = days_between(date_forecast_interval_tuple[0], date_forecast_interval_tuple[1])
        # Create and fit the model
        model = NeuralProphet(
            n_lags=number_days_forecast_period * 2,
            n_forecasts=number_days_forecast_period,
        )

        # Add monthly seasonality
        model = model.add_seasonality(name="monthly", period=30.5, fourier_order=15)

        # Fit the model
        model.fit(df_fit, freq='D', early_stopping=True)

        if display_plot:
            model.plot_parameters()

        self.logger.info('Model trained.')
        return model

    def __get_previous_month_threshold_filter(
            self,
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            nb_months=1
    ):
        today_date = datetime.today().date()

        # If the requested forecast is later than today, we are taking data from the previous current month.
        if date_forecast_upper_bound >= today_date.strftime('%Y-%m-%d'):
            month_lower_bound = today_date.month - (nb_months)
            year_lower_bound = today_date.year
            if month_lower_bound < 1:
                month_lower_bound = month_lower_bound + 12
                year_lower_bound = year_lower_bound - 1
            self.logger.info(f"{month_lower_bound} {year_lower_bound}")
            filter_lower_bound = today_date.replace(day=1, month=month_lower_bound, year=year_lower_bound)
            filter_upper_bound = (today_date.replace(day=1))
            self.logger.info("Upper bound later than today's date.")
        else:
            month_lower_bound = datetime.strptime(date_forecast_lower_bound, '%Y-%m-%d').month - nb_months
            year_lower_bound = datetime.strptime(date_forecast_lower_bound, '%Y-%m-%d').year
            if month_lower_bound < 1:
                month_lower_bound = month_lower_bound + 12
                year_lower_bound = year_lower_bound - 1
            self.logger.info(f"{month_lower_bound} {year_lower_bound}")
            filter_lower_bound = (
                datetime.strptime(date_forecast_lower_bound, '%Y-%m-%d').replace(day=1, month=month_lower_bound,
                                                                                 year=year_lower_bound)
            )
            filter_upper_bound = date_forecast_lower_bound
            self.logger.info("Upper bound not later than today's date.")
        self.logger.info(f'Filter from {filter_lower_bound} to {filter_upper_bound}')
        return filter_lower_bound, filter_upper_bound

    def __compute_average_pay_in_previous_month(
            self,
            df_current_grouped,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        self.logger.info(' -- Start of __compute_average_pay_in_previous_month')
        filter_lower_bound, filter_upper_bound = self.__get_previous_month_threshold_filter(
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            nb_months=1
        )
        df_filter = df_current_grouped[
            (df_current_grouped['created_day'] >= pd.to_datetime(filter_lower_bound))
            & (df_current_grouped['created_day'] < pd.to_datetime(filter_upper_bound))
            ]
        # Compute the average payment per contract
        average_last_month = (df_filter['sum_amount_usd'].sum() / df_filter['count_contract_id'].sum())
        self.logger.info(
            f"Average Last Month: {average_last_month} from {df_filter['created_day'].min()} to {df_filter['created_day'].max()}")  # noqa E501
        return average_last_month

    # Function computing the correction ratio from previous month.
    # This correction ratio is the difference between what would have been the forecast and the actuals.
    # This only applies to heuristics
    def __compute_average_correction_ratio_previous_month(
            self,
            df_current_grouped,
            df_current_due_payments,
            average_pay_in_previous_month,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        self.logger.info(' -- Start of __compute_average_correction_ratio_previous_month')
        filter_lower_bound, filter_upper_bound = self.__get_previous_month_threshold_filter(
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            nb_months=3
        )

        df_filter = (
            df_current_grouped[
                (df_current_grouped['created_day'] >= pd.to_datetime(filter_lower_bound))
                & (df_current_grouped['created_day'] < pd.to_datetime(filter_upper_bound))
                ]
        )

        df_merge = pd.merge(df_filter, df_current_due_payments, left_on=['created_day'], right_on=['created_day'])
        df_merge['correction_ratio'] = (
                df_merge[self.target_column] / (df_merge['count_contract_due_next_day'] * average_pay_in_previous_month)
        )
        average_correction_ration = df_merge['correction_ratio'].mean()
        self.logger.info(
            f"Correction Ratio Last 3 Months: {average_correction_ration} from {df_filter['created_day'].min()} to {df_filter['created_day'].max()}")  # noqa E501
        return average_correction_ration

    # Compute the ratio of inactive contract - only applies for payg
    def __compute_ratio_contracts_inactive(
            self,
            df_payin,
            df_due_payments,
            contract_type,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        if contract_type != 'payg':
            self.logger.info(f"Ratio contracts inactive: 1 - contract type not applicable ({contract_type})")
            return 1
        filter_lower_bound, filter_upper_bound = self.__get_previous_month_threshold_filter(
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            nb_months=1
        )

        df_filter_payin = df_payin[
            (df_payin['created_day'] >= pd.to_datetime(filter_lower_bound))
            & (df_payin['created_day'] < pd.to_datetime(filter_upper_bound))
            ]
        df_filter_due_payments = df_due_payments[
            (df_due_payments['created_day'] >= pd.to_datetime(filter_lower_bound))
            & (df_due_payments['created_day'] < pd.to_datetime(filter_upper_bound))
            ]

        count_contracts_paid = df_filter_payin['count_contract_id'].sum()
        count_contracts_active = df_filter_due_payments['count_contract_due_next_day'].sum()
        ratio_contracts_inactive = count_contracts_paid / count_contracts_active
        self.logger.info(
            f"Ratio contracts inactive: {ratio_contracts_inactive} from {df_filter_payin['created_day'].min()} to {df_filter_payin['created_day'].max()}")  # noqa E501
        return ratio_contracts_inactive

    # Main function computing the forecast using the heuristic - applicable for payg and fixed (except monthly)
    def heuristic_forecast_due_payments_next_day(
            self,
            df_payin_current,
            df_due_current,
            contract_type,
            is_peak,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        self.logger.info(' -- Start of heuristic_forecast_due_payments_next_day')
        average_pay_in_previous_month = self.__compute_average_pay_in_previous_month(
            df_payin_current,
            date_forecast_lower_bound,
            date_forecast_upper_bound
        )

        # If the forecast is for peaks, we apply a correction ratio - the reason behind such a correction is still not explained  # noqa E501
        if is_peak is True:
            average_correction_ratio_previous_month = self.__compute_average_correction_ratio_previous_month(
                df_payin_current,
                df_due_current,
                average_pay_in_previous_month,
                date_forecast_lower_bound,
                date_forecast_upper_bound
            )
        else:
            average_correction_ratio_previous_month = 1

        # Compute the ratio of inactive contracts
        ratio_contracts_inactive = self.__compute_ratio_contracts_inactive(
            df_payin_current,
            df_due_current,
            contract_type,
            date_forecast_lower_bound,
            date_forecast_upper_bound
        )

        # Filter to get only the due payments for the month we want to predict
        df_filter = df_due_current[
            (df_due_current['created_day'] >= date_forecast_lower_bound)
            & (df_due_current['created_day'] < date_forecast_upper_bound)
            ]

        # Rename the columns to fit the same format as NeuralProphet - simplify the computation later
        df_filter = df_filter.rename(columns={'created_day': 'ds'})

        # Compute the forecast
        df_filter['yhat'] = (
                df_filter['count_contract_due_next_day']
                * average_pay_in_previous_month
                * ratio_contracts_inactive
                * average_correction_ratio_previous_month
        )
        df_filter['average_pay_in_previous_month'] = average_pay_in_previous_month
        df_filter['ratio_contracts_inactive'] = ratio_contracts_inactive
        df_filter['average_correction_ratio_previous_month'] = average_correction_ratio_previous_month
        self.logger.info(f"Forecasted amount "
                         f"for {date_forecast_lower_bound} to {date_forecast_upper_bound}:"
                         f" {df_filter['yhat'].iloc[0]}.")
        self.logger.info(f"Individual granularity: {df_filter['avg_payment_due_next_day'].mean()}, "
                         f"Total Granularity: {average_pay_in_previous_month}")

        return df_filter[['yhat',
                          'ds',
                          'count_contract_due_next_day',
                          'average_pay_in_previous_month',
                          'ratio_contracts_inactive',
                          'average_correction_ratio_previous_month'
                          ]]

    # Correct the forecast by setting to 0 all the negative forecast - only applicable for NeuralProphet forecasts.
    def correct_forecast(self, df_forecast):
        df_forecast['yhat_corrected'] = df_forecast['yhat'] * (df_forecast['yhat'] > 0)
        return df_forecast

    # Function to clean the forecast in the case where we want to forecast without actuals
    def clean_forecast_without_actuals(
            self,
            df_forecast,
            agg_iter,
            payment_cycle_scale,
            contract_type,
            is_peak,
            date_start_training,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        self.logger.info(' -- Start of clean_forecast_without_actuals')
        df_forecast_in_dates = (
            df_forecast[
                (df_forecast['ds'] >= date_forecast_lower_bound) & (df_forecast['ds'] < date_forecast_upper_bound)
                ]
        )
        df_forecast_in_dates['is_payday'] = (
            df_forecast_in_dates['ds'].apply(lambda x: is_payday(x, payment_cycle_scale))
        )

        total_forecast = df_forecast_in_dates['yhat_corrected'].sum()

        # Build performance dict
        forecast_performance_agg_monthly = {
            # Breakdown Metadata
            'agg_column': agg_iter,
            'payment_cycle_scale': payment_cycle_scale,
            'contract_type': contract_type,
            'forecast_type': 'end_of_month_payday_peak' if is_peak else 'valley',
            'agg_level': 'monthly',

            # Forecast Metadata
            'train_start_date': date_start_training,
            'train_end_date': date_forecast_lower_bound,
            'forecast_start_date': date_forecast_lower_bound,
            'forecast_end_date': date_forecast_upper_bound,

            # Forecast Performance
            'forecast': total_forecast
        }
        df_forecast_performance_agg_monthly = pd.DataFrame().from_dict([forecast_performance_agg_monthly])

        df_forecast_in_dates.rename(
            columns={'yhat_corrected': 'forecast', 'ds': 'date', 'is_payday': 'is_eom_peak_heuristic'},
            inplace=True
        )
        df_forecast_in_dates['payment_cycle_scale'] = payment_cycle_scale
        df_forecast_in_dates['contract_type'] = contract_type
        df_forecast_in_dates['forecast_type'] = 'end_of_month_payday_peak' if is_peak else 'valley'
        df_forecast_in_dates['agg_column'] = agg_iter
        df_forecast_in_dates['agg_level'] = 'daily'
        df_forecast_in_dates['train_start_date'] = date_start_training
        df_forecast_in_dates['train_end_date'] = date_forecast_lower_bound
        df_forecast_in_dates['forecast_start_date'] = date_forecast_lower_bound
        df_forecast_in_dates['forecast_end_date'] = date_forecast_upper_bound

        if 'count_contract_due_next_day' not in df_forecast_in_dates.columns:
            df_forecast_in_dates['count_contract_due_next_day'] = 0
        if 'average_pay_in_previous_month' not in df_forecast_in_dates.columns:
            df_forecast_in_dates['average_pay_in_previous_month'] = 0
        if 'ratio_contracts_inactive' not in df_forecast_in_dates.columns:
            df_forecast_in_dates['ratio_contracts_inactive'] = 0
        if 'average_correction_ratio_previous_month' not in df_forecast_in_dates.columns:
            df_forecast_in_dates['average_correction_ratio_previous_month'] = 0

        df_forecast_performance_daily = df_forecast_in_dates[
            [
                'date', 'is_eom_peak_heuristic', 'agg_column', 'payment_cycle_scale', 'contract_type',
                'forecast_type', 'agg_level', 'train_start_date', 'train_end_date', 'forecast_start_date',
                'forecast_end_date', 'forecast', 'count_contract_due_next_day', 'average_pay_in_previous_month',
                'ratio_contracts_inactive', 'average_correction_ratio_previous_month'
            ]
        ]
        return df_forecast_performance_agg_monthly, df_forecast_performance_daily

    # Function to clean the forecast in the case where we want to forecast with actuals
    def evaluate_forecast_with_actuals(
            self,
            df_forecast,
            df_test,
            agg_column,
            payment_cycle_scale,
            contract_type,
            is_peak,
            date_start_training,
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            display_plot=True
    ):
        self.logger.info(' -- Start of evaluate_forecast_with_actuals')
        # Filter to get similar dates
        df_forecast_in_dates = (
            df_forecast[
                (df_forecast['ds'] >= date_forecast_lower_bound) & (df_forecast['ds'] < date_forecast_upper_bound)
                ]
        )
        df_test = df_test[:-1]

        # Map it to a similar dataframe
        df_comparison_forecast = df_forecast_in_dates[['yhat_corrected', 'ds']]
        df_comparison_actual = df_test.reset_index()

        df_comparison = pd.merge(df_comparison_forecast, df_comparison_actual, left_on='ds', right_on='created_day')
        df_comparison = set_payday_to_0(df_comparison, payment_cycle_scale)

        # Compute relative error
        df_comparison['relative_error'] = (
                (df_comparison['yhat_corrected'] - df_comparison['sum_amount_usd']) / df_comparison['sum_amount_usd']
        )
        df_comparison['relative_error'] = df_comparison['relative_error'].fillna(0)
        df_comparison['error'] = (df_comparison['yhat_corrected'] - df_comparison['sum_amount_usd'])
        df_comparison['absolute_relative_error'] = abs(df_comparison['relative_error'])

        # Compute total values on the given time period
        total_forecast = df_comparison['yhat_corrected'].sum()
        total_actual = df_comparison['sum_amount_usd'].sum()
        total_relative_error = ((total_forecast - total_actual) / total_actual) * 100
        absolute_total_relative_error = abs(total_relative_error)

        # Absolute Amount USD error
        df_comparison['absolute_error'] = abs(df_comparison['yhat_corrected'] - df_comparison['sum_amount_usd'])
        mean_absolute_error = df_comparison['absolute_error'].mean()

        # Compute MAPE and Weighted MAPE
        mean_absolute_percentage_error = df_comparison['absolute_relative_error'].mean()
        mean_absolute_percentage_error_weighted = sum(
            df_comparison['absolute_relative_error'] * df_comparison['sum_amount_usd']) / (
                                                          sum(df_comparison['sum_amount_usd']) + 0.0001)

        # Print results
        self.logger.info(
            f'On the period {date_forecast_lower_bound} to {date_forecast_upper_bound} '
            f'forecast: {total_forecast:.0f} USD '
            f'actual: {total_actual:.0f} USD relative_error: {total_relative_error:.2f} %'
        )
        self.logger.info(
            f'MAPE: {mean_absolute_percentage_error * 100:.2f} %  '
            f'Weighted MAPE: {mean_absolute_percentage_error_weighted * 100:.2f} %  '
            f'MAE: {mean_absolute_error}'
        )

        # Build performance dict
        forecast_performance_agg_monthly = {
            # Breakdown Metadata
            'agg_column': agg_column,
            'payment_cycle_scale': payment_cycle_scale,
            'contract_type': contract_type,
            'forecast_type': 'end_of_month_payday_peak' if is_peak else 'valley',
            'agg_level': 'monthly',

            # Forecast Metadata
            'train_start_date': date_start_training,
            'train_end_date': date_forecast_lower_bound,
            'forecast_start_date': date_forecast_lower_bound,
            'forecast_end_date': date_forecast_upper_bound,

            # Forecast Performance
            'forecast': total_forecast,
            'actual': total_actual,
            'relative_error': total_relative_error,
            'absolute_relative_error': absolute_total_relative_error,
            'mean_absolute_percentage_error': mean_absolute_percentage_error,
            'mean_absolute_percentage_error_weighted': mean_absolute_percentage_error_weighted,
            'mean_absolute_error': mean_absolute_error
        }
        df_forecast_performance_agg_monthly = pd.DataFrame().from_dict([forecast_performance_agg_monthly])

        df_forecast_performance_daily = df_comparison[
            ['yhat_corrected', 'ds', 'sum_amount_usd', 'error', 'absolute_error', 'relative_error',
             'absolute_relative_error', 'is_payday']].copy()
        df_forecast_performance_daily['agg_column'] = agg_column
        df_forecast_performance_daily['payment_cycle_scale'] = payment_cycle_scale
        df_forecast_performance_daily['contract_type'] = contract_type
        df_forecast_performance_daily['forecast_type'] = 'end_of_month_payday_peak' if is_peak else 'valley'
        df_forecast_performance_daily['agg_level'] = 'daily'
        df_forecast_performance_daily['train_start_date'] = date_start_training
        df_forecast_performance_daily['train_end_date'] = date_forecast_lower_bound
        df_forecast_performance_daily['forecast_start_date'] = date_forecast_lower_bound
        df_forecast_performance_daily['forecast_end_date'] = date_forecast_upper_bound
        df_forecast_performance_daily.rename(
            columns={'yhat_corrected': 'forecast', 'sum_amount_usd': 'actual', 'ds': 'date',
                     'is_payday': 'is_eom_peak_heuristic'}, inplace=True)

        df_forecast_performance_daily = df_forecast_performance_daily[
            ['date', 'is_eom_peak_heuristic', 'agg_column', 'payment_cycle_scale', 'contract_type',
             'forecast_type', 'agg_level', 'train_start_date', 'train_end_date', 'forecast_start_date',
             'forecast_end_date', 'forecast', 'actual', 'error', 'absolute_error', 'relative_error',
             'absolute_relative_error']]

        return df_forecast_performance_agg_monthly, df_forecast_performance_daily

    def build_model_name(
            self,
            date_forecast_lower_bound,
            date_forecast_upper_bound,
            required_agg,
            agg_iter,
            payment_cycle_scale,
            contract_type
    ) -> str:
        self.logger.info(' -- Start of build_model_name')
        return f'model_{self.version_name}_date_forecast_lower_bound_{date_forecast_lower_bound}_date_forecast_upper_bound_{date_forecast_upper_bound}_agg_column_{agg_iter}_payment_cycle_scale_{payment_cycle_scale}_contract_type_{contract_type}'  # noqa E501

    def save_model(
        self,
        model,
        model_name: str,
        s3_models_path: str = None
    ):
        self.logger.info(' -- Start of save_model')
        model.history = 0
        model.history_dates = 0
        model.stan_backend = None

        if not os.path.exists("model/"):
            self.logger.info("Creating local models directory")
            os.mkdir("model/")

        local_model_path = f"model/{model_name}.pkl"

        self.logger.info(f"Saving model locally at {local_model_path}")
        with open(f'model/{model_name}.pkl', "wb") as f:
            # dump information to that file
            pickle.dump(model, f)

        if s3_models_path:
            s3_model_path = f"{s3_models_path}/{model_name}.pkl"

            self.logger.info(f'Moving Model from {local_model_path} to {s3_model_path}.')

            self.aws_client.from_local_to_s3(
                local_file_path=local_model_path,
                s3_file_path=s3_model_path
            )

            self.logger.info("Removing local files after successfully upload.")
            OsUtils.remove_file(path=local_model_path)

    def build_output_path_daily_and_monthly(
            self,
            agg_iter,
            required_agg,
            payment_cycle_scale,
            contract_type,
            is_peak,
            is_run_mode_forecast,
            date_forecast_lower_bound,
            date_forecast_upper_bound
    ):
        self.logger.info(' -- Start of build_output_path_daily_and_monthly_valley')
        if is_peak:
            forecast_type = 'peak'
            monthly_path = self.monthly_path_peak_without_actuals if is_run_mode_forecast else self.monthly_path_peak_with_actuals  # noqa E501
            daily_path = self.daily_path_peak_without_actuals if is_run_mode_forecast else self.daily_path_peak_with_actuals  # noqa E501
        else:
            forecast_type = 'valley'
            monthly_path = self.monthly_path_valley_without_actuals if is_run_mode_forecast else self.monthly_path_valley_with_actuals  # noqa E501
            daily_path = (
                self.daily_path_valley_without_actuals if is_run_mode_forecast else self.daily_path_valley_with_actuals
            )
        file_name = f'forecast_type_{forecast_type}_version_{self.version_name}_agg_type_{required_agg}_agg_column_{agg_iter}_payment_cycle_scale_{payment_cycle_scale}_contract_type_{contract_type}_date_forecast_lower_bound_{date_forecast_lower_bound}_date_forecast_upper_bound_{date_forecast_upper_bound}.csv'  # noqa E501
        return daily_path + file_name, monthly_path + file_name

    def save_forecast(
            self,
            df_forecast_performance_daily,
            df_forecast_performance_agg_monthly,
            output_path_daily,
            output_path_monthly
    ):
        self.logger.info(f' -- Start of save_forecast - save in {output_path_daily} and {output_path_monthly}')
        df_forecast_performance_agg_monthly.to_csv(output_path_monthly, index=False)
        df_forecast_performance_daily.to_csv(output_path_daily, index=False)

    def is_iter_to_train(self, payment_cycle_scale, contract_type):
        self.logger.info(' -- Start of is_iter_to_train')
        return ((payment_cycle_scale == 'monthly' and contract_type == 'payg')
                or (contract_type == 'milestone' and payment_cycle_scale == 'not_available'))
