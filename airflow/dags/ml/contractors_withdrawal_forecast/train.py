from resource import getrusage, RUSAGE_SELF

from ml.contractors_withdrawal_forecast.data_operations.data_operations_payin import DataOperationsPayin
from ml.contractors_withdrawal_forecast.data_operations.data_operations_utils import (
    extract_payday,
    split_train_and_test,
    group_payin_per_month,
    define_list_date_forecast_dynamic
)
from ml.contractors_withdrawal_forecast.contractors_forecast_model import ContractorsForecastModel
from ml.contractors_withdrawal_forecast.utils.log.log_utils import get_logger
from ml.contractors_withdrawal_forecast.config import (
    DISPLAY_PLOT,
    DATE_START_TRAINING,
    IS_DYNAMIC_DATE_DEFINITION,
    LIST_DATE_FORECAST_INTERVAL,
    TARGET_COLUMN,
    LIST_EXEC_PARAMS
)


class Train():
    """
    Contractors Withdrawal Forecast model training class.
    """

    def __init__(self, snowflake_credentials: dict, s3_models_path: str = None) -> None:
        self.snowflake_credentials = snowflake_credentials

        self.logger = get_logger()

        self.s3_models_path = s3_models_path

        # Build the data operation class, supporting on data wrangling
        self.data_operations_payin = DataOperationsPayin(
            snowflake_credentials=snowflake_credentials
        )
        self.contractors_forecast_model = ContractorsForecastModel(
            snowflake_credentials=snowflake_credentials
        )

    def __set_exec_params(self, exec_params: dict) -> None:
        self.logger.info(f'Setting new exec params ({exec_params})')
        self.data_operations_payin.set_exec_params(exec_params)
        self.contractors_forecast_model.set_exec_params(exec_params)

    def run(self):
        self.logger.info('==> Starting Model Training run()')

        list_errors = []

        list_date_forecast_interval_dynamic = define_list_date_forecast_dynamic(IS_DYNAMIC_DATE_DEFINITION,
                                                                                LIST_DATE_FORECAST_INTERVAL)

        for exec_params in LIST_EXEC_PARAMS:

            self.logger.info(f'====== EXEC PARAMS {exec_params} ======')
            self.__set_exec_params(exec_params)

            # Load the data
            df_payin_grouped = self.data_operations_payin.load_and_prepare_pay_in()

            # Prepare the list of iteration.
            list_agg, list_payment_cycle_scale, list_contract_type = self.data_operations_payin.get_iter_list(
                df_payin_grouped,
                n_top=exec_params['n_top_records']
            )

            if len(exec_params['agg_column_force_run']) > 0:
                list_agg = exec_params['agg_column_force_run']
            else:
                list_agg = list_agg

            list_errors = []

            for agg_iter in list_agg:
                df_payin_filter_grouped = self.data_operations_payin.filter_inactive_agg(df_payin_grouped, agg_iter)

                for date_forecast_interval_tuple in list_date_forecast_interval_dynamic:
                    date_forecast_lower_bound, date_forecast_upper_bound = date_forecast_interval_tuple

                    for payment_cycle_scale in list_payment_cycle_scale:

                        for contract_type in list_contract_type:
                            self.logger.info(
                                f'-- Start process for date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}'  # noqa E501
                            )
                            # We are only training a model of the payment cycle scale monthly and contract type payg
                            if not self.contractors_forecast_model.is_iter_to_train(payment_cycle_scale, contract_type):
                                self.logger.info('Payment cycle scale and contract type not matching with expected filter. Continue.')  # noqa E501
                                continue

                            df_payin_current = self.data_operations_payin.filter_current_iter(
                                df_payin_filter_grouped,
                                agg_iter,
                                payment_cycle_scale,
                                contract_type
                            )

                            try:
                                # Case where we want to train the model for milestone contract
                                if contract_type == 'milestone':
                                    df_train, df_test = split_train_and_test(
                                        df_payin_current,
                                        date_forecast_lower_bound,
                                        date_forecast_upper_bound
                                    )
                                    trained_model = self.contractors_forecast_model.fit_neural_prophet_milestone(
                                        df_train,
                                        date_forecast_interval_tuple,
                                        display_plot=DISPLAY_PLOT
                                    )
                                else:  # Otherwise, we train the model for payg monthly
                                    df_payin_current = extract_payday(df_payin_current,
                                                                      'created_day',
                                                                      TARGET_COLUMN,
                                                                      payment_cycle_scale,
                                                                      DATE_START_TRAINING,
                                                                      date_forecast_upper_bound)
                                    df_payin_current = group_payin_per_month(df_payin_current)
                                    df_train, df_test = split_train_and_test(df_payin_current,
                                                                             date_forecast_lower_bound,
                                                                             date_forecast_upper_bound)
                                    trained_model = self.contractors_forecast_model.train_neural_prophet_payday(
                                        df_train,
                                        display_plot=DISPLAY_PLOT
                                    )

                                self.contractors_forecast_model.save_model(
                                    trained_model,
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
                            except Exception as e:
                                self.logger.info(
                                    f'Error in the inference of date_forecast_lower_bound: {date_forecast_lower_bound}, date_forecast_upper_bound: {date_forecast_upper_bound}, agg_iter: {agg_iter}, payment_cycle_scale: {payment_cycle_scale}, contract_type: {contract_type}'  # noqa E501
                                )
                                self.logger.info(e)
                                list_errors.append({'date_forecast_lower_bound': date_forecast_lower_bound,
                                                    'date_forecast_upper_bound': date_forecast_upper_bound,
                                                    'agg_iter': agg_iter,
                                                    'payment_cycle_scale': payment_cycle_scale,
                                                    'contract_type': contract_type})
        self.logger.info(f'Errors in the training - number of errors: {len(list_errors)} - {list_errors}')
        self.logger.info(f' ==> End of run() -- {getrusage(RUSAGE_SELF).ru_maxrss} bytes used {getrusage(RUSAGE_SELF).ru_maxrss / 10 ** 9} GB')  # noqa E501
