from ml.contractors_withdrawal_forecast.data_operations.data_operations_payin import (
    DataOperationsPayin
)
from ml.contractors_withdrawal_forecast.data_operations.data_operations_due_payment import (
    DataOperationsDuePayment
)
from ml.contractors_withdrawal_forecast.consolidate_forecast import (
    ConsolidateForecast
)
from ml.contractors_withdrawal_forecast.data_operations.data_operations_utils import (
    extract_payday,
    split_train_and_test,
    group_payin_per_month,
    group_due_current,
    define_list_date_forecast_dynamic
)

from ml.contractors_withdrawal_forecast.contractors_forecast_model import (
    ContractorsForecastModel
)

from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger

from ml.contractors_withdrawal_forecast.config import (
    IS_RUN_MODE_FORECAST,
    DATE_START_TRAINING,
    LIST_DATE_FORECAST_INTERVAL,
    IS_DYNAMIC_DATE_DEFINITION,
    TARGET_COLUMN,
    LIST_EXEC_PARAMS
)

from resource import getrusage, RUSAGE_SELF


class Infer():
    """
    Contractors Withdrawal Forecast model inference class.
    """

    def __init__(self, snowflake_credentials: dict, s3_models_path: str = None) -> None:
        self.snowflake_credentials = snowflake_credentials

        self.logger = get_logger()

        self.s3_models_path = s3_models_path

        # Build the data operation class, supporting on data wrangling
        self.data_operations_payin = DataOperationsPayin(
            snowflake_credentials=snowflake_credentials
        )
        self.data_operations_due_payment = DataOperationsDuePayment(
            snowflake_credentials=snowflake_credentials
        )

        self.consolidate_forecast = ConsolidateForecast(
            snowflake_credentials=snowflake_credentials
        )

        # Model Helper class helps on computing all forecasts (heuristics & time series)
        self.contractors_forecast_model = ContractorsForecastModel(
            snowflake_credentials=snowflake_credentials
        )

    def __set_exec_params(self, exec_params: dict) -> None:
        self.logger.info(f'Setting new exec params ({exec_params})')
        self.data_operations_due_payment.set_exec_params(exec_params)
        self.data_operations_payin.set_exec_params(exec_params)
        self.consolidate_forecast.set_exec_params(exec_params)
        self.contractors_forecast_model.set_exec_params(exec_params)

    def run(self):

        self.logger.info('==> Starting Contractors Withdraw Forecast Model Infer run()')

        list_errors = []

        list_date_forecast_interval_dynamic = define_list_date_forecast_dynamic(IS_DYNAMIC_DATE_DEFINITION,
                                                                                LIST_DATE_FORECAST_INTERVAL)

        for exec_params in LIST_EXEC_PARAMS:
            self.logger.info(f'====== EXEC PARAMS {exec_params} ======')
            self.__set_exec_params(exec_params)

            # Load the data
            df_due_payment = self.data_operations_due_payment.load_and_prepare_due_payment()
            df_payin_grouped = self.data_operations_payin.load_and_prepare_pay_in()

            # Prepare the list of iteration.
            list_agg, list_payment_cycle_scale, list_contract_type = (
                self.data_operations_payin.get_iter_list(
                    df_payin_grouped,
                    n_top=exec_params['n_top_records']
                )
            )

            if len(exec_params['agg_column_force_run']) > 0:
                list_agg = exec_params['agg_column_force_run']
            else:
                list_agg = list_agg

            # First we iterate over each of the aggregate we want to forecast for,
            # for instance for financial account forecasts we'll iterate over each of them
            for agg_iter in list_agg:
                # Filter the months when a financial account was inactive, it's helping the time series analysis.
                df_payin_filter_grouped = self.data_operations_payin.filter_inactive_agg(df_payin_grouped, agg_iter)

                # Iterate over the different months to forecast
                for date_forecast_interval_tuple in list_date_forecast_interval_dynamic:
                    date_forecast_lower_bound, date_forecast_upper_bound = date_forecast_interval_tuple

                    # Iterate over the different payment cycle scale (weekly, biweekly, semimonthly, monthly)
                    for payment_cycle_scale in list_payment_cycle_scale:

                        # Iterate over each contract_type (milestone, payg, fixed)
                        for contract_type in list_contract_type:

                            # Iterate over peak and valley logic, see filter bellow to understand the logic applied.
                            for is_peak in [True, False]:
                                try:
                                    self.logger.info(f'-- Start process for date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}, is_peak: {is_peak}')  # noqa E501

                                    # As there is no payment cycle scale for milestone, if we are on the iteration
                                    # where we have a payment cycle we pass to avoid re-computation.
                                    if contract_type == 'milestone' and payment_cycle_scale != 'not_available':
                                        continue
                                    # Some of the pay-in do not have contract type mapped,
                                    # for these cases, skip this iteration
                                    elif ((payment_cycle_scale == 'not_available' and contract_type != 'milestone')
                                          or contract_type == 'not_available'):
                                        continue

                                    # Filter both dataframe to only get the records matching the current iteration.
                                    df_payin_current = self.data_operations_payin.filter_current_iter(
                                        df_payin_filter_grouped,
                                        agg_iter,
                                        payment_cycle_scale,
                                        contract_type
                                    )

                                    # TODO: Add the filter here to remove data from the month we want to predict.
                                    df_due_current = self.data_operations_due_payment.filter_current_iter(
                                        df_due_payment,
                                        agg_iter,
                                        payment_cycle_scale,
                                        contract_type
                                    )

                                    # Check to ensure that we have records for this iteration, if not, we go next
                                    if self.data_operations_payin.is_iter_with_records(
                                        df_payin_current,
                                        date_forecast_lower_bound,
                                        date_forecast_upper_bound
                                    ) is False:
                                        self.logger.info('No records for this iter, going next.')
                                        continue

                                    # For the payment_cycle_scale monthly we are using peaks logic.
                                    if (payment_cycle_scale == 'monthly') and (is_peak is True):
                                        # We modify the current df to ensure that we only have values on peak days.
                                        df_payin_current = extract_payday(
                                            df_payin_current,
                                            'created_day',
                                            TARGET_COLUMN,
                                            payment_cycle_scale,
                                            DATE_START_TRAINING,
                                            date_forecast_upper_bound
                                        )

                                        df_payin_current = extract_payday(
                                            df_payin_current,
                                            'created_day',
                                            'count_contract_id',
                                            payment_cycle_scale,
                                            DATE_START_TRAINING,
                                            date_forecast_upper_bound
                                        )

                                        df_due_current = extract_payday(
                                            df_due_current,
                                            'created_day',
                                            'count_contract_due_next_day',
                                            payment_cycle_scale,
                                            DATE_START_TRAINING,
                                            date_forecast_upper_bound
                                        )

                                        # Group the data monthly, so we have the sum of amount_usd and count per month.
                                        df_payin_current = group_payin_per_month(df_payin_current)
                                        df_due_current = group_due_current(df_due_current)

                                        # Split data between train and test,
                                        # train being all the data before the month we want to forecast.
                                        # Test being the monthw we want to forecast
                                        df_train, df_test = split_train_and_test(
                                            df_payin_current,
                                            date_forecast_lower_bound,
                                            date_forecast_upper_bound
                                        )

                                        # PAYG MONTHLY -> NEURAL PROPHET 1 DAY (peak)
                                        if contract_type == 'payg':
                                            df_forecast = self.contractors_forecast_model.infer_neural_prophet_payday(
                                                df_train,
                                                s3_models_path=self.s3_models_path,
                                                model_name=self.contractors_forecast_model.build_model_name(
                                                    date_forecast_lower_bound,
                                                    date_forecast_upper_bound,
                                                    exec_params['required_agg'],
                                                    agg_iter,
                                                    payment_cycle_scale,
                                                    contract_type
                                                )
                                            )

                                        # FIXED MONTHLY -> HEURISTIC 1 DAY (peak)
                                        elif contract_type == 'fixed':
                                            df_forecast = (
                                                self.contractors_forecast_model.heuristic_forecast_due_payments_next_day(  # noqa E501
                                                    df_train,
                                                    df_due_current,
                                                    contract_type,
                                                    is_peak,
                                                    date_forecast_lower_bound,
                                                    date_forecast_upper_bound
                                                )
                                            )
                                    # MILESTONE -> NEURAL PROPHET 30 DAYS
                                    elif (contract_type == 'milestone') and (is_peak is False):
                                        # Split data between train and test, train being all the data before the month
                                        # we want to forecast.
                                        # Test being the monthw we want to forecast
                                        df_train, df_test = split_train_and_test(
                                            df_payin_current,
                                            date_forecast_lower_bound,
                                            date_forecast_upper_bound
                                        )

                                        df_forecast = self.contractors_forecast_model.infer_neural_prophet_milestone(
                                            df_train,
                                            date_forecast_lower_bound,
                                            date_forecast_upper_bound,
                                            model_name=self.contractors_forecast_model.build_model_name(
                                                date_forecast_lower_bound,
                                                date_forecast_upper_bound,
                                                exec_params['required_agg'],
                                                agg_iter,
                                                payment_cycle_scale,
                                                contract_type
                                            ),
                                            s3_models_path=self.s3_models_path
                                        )

                                    # THE REST -> HEURISTIC 30 DAYS
                                    elif is_peak is False:
                                        # Split data between train and test, train being all the data before the month
                                        # we want to forecast.
                                        # Test being the monthw we want to forecast
                                        df_train, df_test = split_train_and_test(
                                            df_payin_current,
                                            date_forecast_lower_bound,
                                            date_forecast_upper_bound
                                        )

                                        df_forecast = (
                                            self.contractors_forecast_model.heuristic_forecast_due_payments_next_day(
                                                df_train,
                                                df_due_current,
                                                contract_type,
                                                is_peak,
                                                date_forecast_lower_bound,
                                                date_forecast_upper_bound
                                            )
                                        )
                                    else:
                                        self.logger.info('No forecast computed for this combination of parameters')
                                        continue

                                    # Similar logic for all forecasts, we correct the forecast to remove negative
                                    # values (useful for NeuralProphet forecasts)
                                    df_forecast = self.contractors_forecast_model.correct_forecast(df_forecast)

                                    # If we run the script to perform only the forecast of the upcoming months
                                    # - in these cases no comparison to actuals are performed
                                    if IS_RUN_MODE_FORECAST is True:
                                        df_forecast_performance_agg_monthly, df_forecast_performance_daily = (
                                            self.contractors_forecast_model.clean_forecast_without_actuals(
                                                df_forecast,
                                                agg_iter,
                                                payment_cycle_scale,
                                                contract_type, is_peak,
                                                DATE_START_TRAINING,
                                                date_forecast_lower_bound,
                                                date_forecast_upper_bound
                                            )
                                        )
                                    else:
                                        # Compute the performance of the forecast.
                                        df_forecast_performance_agg_monthly, df_forecast_performance_daily = (
                                            self.contractors_forecast_model.evaluate_forecast_with_actuals(
                                                df_forecast,
                                                df_test,
                                                agg_iter,
                                                payment_cycle_scale,
                                                contract_type,
                                                is_peak,
                                                DATE_START_TRAINING,
                                                date_forecast_lower_bound,
                                                date_forecast_upper_bound
                                            )
                                        )

                                    # Function building the path that will be used to save the forecast
                                    daily_output_path, monthly_output_path = (
                                        self.contractors_forecast_model.build_output_path_daily_and_monthly(
                                            agg_iter,
                                            exec_params['required_agg'],
                                            payment_cycle_scale,
                                            contract_type,
                                            is_peak,
                                            IS_RUN_MODE_FORECAST,
                                            date_forecast_lower_bound,
                                            date_forecast_upper_bound
                                        )
                                    )

                                    # Function saving the forecast
                                    self.contractors_forecast_model.save_forecast(
                                        df_forecast_performance_daily,
                                        df_forecast_performance_agg_monthly,
                                        daily_output_path,
                                        monthly_output_path
                                    )
                                except Exception as e:
                                    self.logger.info(f'Error in the inference of date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}, is_peak: {is_peak}')  # noqa E501
                                    self.logger.info(e)
                                    list_errors.append({'date_forecast_lower_bound': date_forecast_lower_bound,
                                                        'date_forecast_upper_bound': date_forecast_upper_bound,
                                                        'agg_iter': agg_iter,
                                                        'payment_cycle_scale': payment_cycle_scale,
                                                        'contract_type': contract_type,
                                                        'is_peak': is_peak})

            # Once we are done with all of the forecast, we have a function doing the consolidation of these forecast.
            # This is the step where we are computing payouts.
            self.consolidate_forecast.consolidate_results(
                IS_RUN_MODE_FORECAST,
                df_payin=df_payin_grouped
            )

        # Save all newly created file in snowflake.
        self.consolidate_forecast.save_forecast_to_snowflake(LIST_EXEC_PARAMS, IS_RUN_MODE_FORECAST)

        # Cleanup Temporary Files after Running the Consolidation Job
        self.consolidate_forecast.cleanup_temp_files(IS_RUN_MODE_FORECAST)
        # self.contractors_forecast_model.cleanup_temp_files()

        self.logger.info(f'Errors in the inference - number of errors: {len(list_errors)} - {list_errors}')
        self.logger.info(f' ==> End of run() -- '
                         f'{getrusage(RUSAGE_SELF).ru_maxrss} bytes '
                         f'used {getrusage(RUSAGE_SELF).ru_maxrss / 10 ** 9} GB')
