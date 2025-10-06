import unittest

from datetime import datetime

from unittest.mock import patch, Mock

from slack_bolt import App
from slack_sdk.web.slack_response import SlackResponse

from deel_custom_packages.hooks.services.slack.slack_sdk_hook import SlackSDKHook


class TestSlackSdkHook(unittest.TestCase):
    """
    Deel SlackSdkHook Unit Tests Class.
    """

    def setUp(self):
        self.slack_sdk_hook = SlackSDKHook(
            token="some-token",
            signing_secret="some-signing-secret"
        )

    def fixture_slack_users_conversations_api_response(self):
        return {
            "ok": True,
            "channels": [
                {
                    "id": "C123345687",
                    "created": 1711035134,
                    "creator": "U123213213",
                    "is_org_shared": False,
                    "is_im": False,
                    "context_team_id": "T123213213213",
                    "updated": 1755076692492,
                    "name": "some-channel-name-1",
                    "name_normalized": "some-channel-name-1",
                    "is_channel": True,
                    "is_group": False,
                    "is_mpim": False,
                    "is_private": False,
                    "is_archived": False,
                    "is_general": False,
                    "is_shared": True,
                    "is_ext_shared": True,
                    "unlinked": 0,
                    "is_pending_ext_shared": False,
                    "pending_shared": [],
                    "parent_conversation": None,
                    "conversation_host_id": "E12321321321",
                    "purpose": {
                        "value": "\nAdmin Link: ",
                        "creator": "U12312312",
                        "last_set": 1724620411
                    },
                    "topic": {
                        "value": "",
                        "creator": "",
                        "last_set": 0
                    },
                    "pending_connected_team_ids": [],
                    "is_global_shared": False,
                    "is_org_default": False,
                    "is_org_mandatory": False,
                    "properties": {},
                    "is_moved": 0,
                    "previous_names": []
                },
                {
                    "id": "C123345687",
                    "created": 1711035134,
                    "creator": "U123213213",
                    "is_org_shared": False,
                    "is_im": False,
                    "context_team_id": "T123213213213",
                    "updated": 1755076692492,
                    "name": "some-channel-name-2",
                    "name_normalized": "some-channel-name-2",
                    "is_channel": True,
                    "is_group": False,
                    "is_mpim": False,
                    "is_private": False,
                    "is_archived": False,
                    "is_general": False,
                    "is_shared": True,
                    "is_ext_shared": True,
                    "unlinked": 0,
                    "is_pending_ext_shared": False,
                    "pending_shared": [],
                    "parent_conversation": None,
                    "conversation_host_id": "E12321321321",
                    "purpose": {
                        "value": "\nAdmin Link: ",
                        "creator": "U12312312",
                        "last_set": 1724620411
                    },
                    "topic": {
                        "value": "",
                        "creator": "",
                        "last_set": 0
                    },
                    "pending_connected_team_ids": [],
                    "is_global_shared": False,
                    "is_org_default": False,
                    "is_org_mandatory": False,
                    "properties": {},
                    "is_moved": 0,
                    "previous_names": []
                }
            ],
            "response_metadata": {
                "next_cursor": None
            }
        }

    def fixture_conversations_history_api_response(self):
        return {
            "ok": True,
            "messages": [
                {
                    "subtype": "bot_message",
                    "text": ":my-slack-message",
                    "username": "Deel Update",
                    "attachments": [
                        {
                            "image_url": "https://message.com",
                            "image_width": 746,
                            "image_height": 560,
                            "image_bytes": 27532,
                            "from_url": "https://message.com",
                            "service_icon": "https://message.com",
                            "id": 1,
                            "original_url": "https://message.com",
                            "fallback": "Changelog",
                            "text": "Some Message Text.",
                            "title": "Changelog",
                            "title_link": "https://message.com",
                            "service_name": "xyz.com"
                        }
                    ],
                    "type": "message",
                    "ts": "1755076544.369549",
                    "edited": {
                        "user": "A41654654164655",
                        "ts": "1755076546.000000"
                    },
                    "bot_id": "A54646656",
                    "app_id": "A466665465",
                    "team": "T06QGE48XMZ",
                    "bot_profile": {
                        "id": "A16541654656",
                        "deleted": False,
                        "name": "Bot Name",
                        "updated": 1711621146,
                        "app_id": "A1616656",
                        "user_id": "U4654645665",
                        "icons": {
                            "image_36": "https://message.com",
                            "image_48": "https://message.com",
                            "image_72": "https://message.com"
                        },
                        "team_id": "T16546541656"
                    },
                    "blocks": [],
                    "language": {
                        "locale": "en",
                        "is_reliable": True
                    },
                    "reactions": []
                },
                {
                    "subtype": "bot_message",
                    "text": "my-slack-message-2",
                    "username": "Deel Update",
                    "attachments": [
                        {
                            "image_url": "https://message.com",
                            "image_width": 746,
                            "image_height": 560,
                            "image_bytes": 27532,
                            "from_url": "https://message.com",
                            "service_icon": "https://message.com",
                            "id": 1,
                            "original_url": "https://message.com",
                            "fallback": "Changelog",
                            "text": "Some Message Text.",
                            "title": "Changelog",
                            "title_link": "https://message.com",
                            "service_name": "xyz.com"
                        }
                    ],
                    "type": "message",
                    "ts": "1755076544.369549",
                    "edited": {
                        "user": "A41654654164655",
                        "ts": "1755076546.000000"
                    },
                    "bot_id": "A54646656",
                    "app_id": "A466665465",
                    "team": "T06QGE48XMZ",
                    "bot_profile": {
                        "id": "A16541654656",
                        "deleted": False,
                        "name": "Bot Name",
                        "updated": 1711621146,
                        "app_id": "A1616656",
                        "user_id": "U4654645665",
                        "icons": {
                            "image_36": "https://message.com",
                            "image_48": "https://message.com",
                            "image_72": "https://message.com"
                        },
                        "team_id": "T16546541656"
                    },
                    "blocks": [],
                    "language": {
                        "locale": "en",
                        "is_reliable": True
                    },
                    "reactions": []
                }
            ],
            "has_more": True,
            "pin_count": 0,
            "channel_actions_ts": None,
            "channel_actions_count": 0,
            "response_metadata": {
                "next_cursor": None
            }
        }

    @patch.object(App, '__init__')
    def test_get_slack_app_creating_the_slack_app_instance(self, slack_bolt_mock):

        slack_bolt_mock.return_value = None

        get_slack_app_function = getattr(
            self.slack_sdk_hook, '_SlackSDKHook__get_slack_app'
        )

        self.assertIsNone(self.slack_sdk_hook.app_instance)

        get_slack_app_function()
        get_slack_app_function()

        self.assertIsNotNone(self.slack_sdk_hook.app_instance)

        self.assertEqual(slack_bolt_mock.call_count, 1)

    @patch.object(App, 'client')
    @patch.object(App, '__init__')
    def test_get_user_conversations_single_page_return(self, slack_bolt_mock, slack_bolt_client_mock):

        api_response_data = self.fixture_slack_users_conversations_api_response()

        user_conversations_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=api_response_data
        )

        user_conversations_mock = Mock()

        slack_bolt_mock.return_value = None
        slack_bolt_client_mock.users_conversations = user_conversations_mock

        user_conversations_mock.return_value = user_conversations_response

        channels, _ = self.slack_sdk_hook.get_user_conversations(
            get_all_results=False
        )

        self.assertEqual(user_conversations_mock.call_count, 1)
        self.assertListEqual(channels, api_response_data['channels'])

    @patch.object(App, 'client')
    @patch.object(App, '__init__')
    def test_get_user_conversations_all_page_return(self, slack_bolt_mock, slack_bolt_client_mock):

        first_call_api_response_data = self.fixture_slack_users_conversations_api_response()
        first_call_api_response_data["response_metadata"]["next_cursor"] = 'cursor_value'

        first_call_user_conversations_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=first_call_api_response_data
        )

        second_call_api_response_data = self.fixture_slack_users_conversations_api_response()
        second_call_api_response_data["response_metadata"]["next_cursor"] = None

        second_call_user_conversations_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=second_call_api_response_data
        )

        user_conversations_mock = Mock()

        slack_bolt_mock.return_value = None
        slack_bolt_client_mock.users_conversations = user_conversations_mock

        user_conversations_mock.side_effect = [
            first_call_user_conversations_response,
            second_call_user_conversations_response
        ]

        self.slack_sdk_hook.get_user_conversations(
            get_all_results=True
        )

        self.assertEqual(user_conversations_mock.call_count, 2)

    @patch.object(App, 'client')
    @patch.object(App, '__init__')
    def test_get_conversations_history_single_page_return(self, slack_bolt_mock, slack_bolt_client_mock):

        channel_id = "channel_id"
        start_timestamp = datetime.now().timestamp()
        end_timestamp = datetime.now().timestamp()

        api_response_data = self.fixture_conversations_history_api_response()

        api_response_data["messages"] = [
            {
                **message,
                "channel_id": channel_id,
                "_filter_from": float(start_timestamp),
                "_filter_to": float(end_timestamp)
            }
            for message in api_response_data["messages"]
        ]
        api_response_data["response_metadata"]["next_cursor"] = None

        conversations_history_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=api_response_data
        )

        conversation_history_mock = Mock()

        slack_bolt_mock.return_value = None
        slack_bolt_client_mock.conversations_history = conversation_history_mock

        conversation_history_mock.return_value = conversations_history_response

        messages, _ = self.slack_sdk_hook.get_conversations_history(
            channel_id=channel_id,
            start_timestamp=start_timestamp,
            end_timestamp=end_timestamp
        )

        self.assertEqual(conversation_history_mock.call_count, 1)
        self.assertListEqual(messages, api_response_data['messages'])

    @patch.object(App, 'client')
    @patch.object(App, '__init__')
    def test_get_conversations_history_all_page_return(self, slack_bolt_mock, slack_bolt_client_mock):

        channel_id = "channel_id"
        start_timestamp = datetime.now().timestamp()
        end_timestamp = datetime.now().timestamp()

        first_call_api_response_data = self.fixture_conversations_history_api_response()
        first_call_api_response_data["messages"] = [
            {
                **message,
                "channel_id": channel_id,
                "_filter_from": float(start_timestamp),
                "_filter_to": float(end_timestamp)
            }
            for message in first_call_api_response_data["messages"]
        ]
        first_call_api_response_data["response_metadata"]["next_cursor"] = 'cursor_value'

        first_call_conversation_history_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=first_call_api_response_data
        )

        second_call_api_response_data = self.fixture_conversations_history_api_response()
        second_call_api_response_data["messages"] = [
            {
                **message,
                "channel_id": channel_id,
                "_filter_from": float(start_timestamp),
                "_filter_to": float(end_timestamp)
            }
            for message in second_call_api_response_data["messages"]
        ]
        second_call_api_response_data["response_metadata"]["next_cursor"] = None

        second_call_conversation_history_response = SlackResponse(
            client={},
            http_verb='GET',
            api_url='https://some-url',
            req_args={},
            headers={},
            status_code=200,
            data=second_call_api_response_data
        )

        conversation_history_mock = Mock()

        slack_bolt_mock.return_value = None
        slack_bolt_client_mock.conversations_history = conversation_history_mock

        conversation_history_mock.side_effect = [
            first_call_conversation_history_response,
            second_call_conversation_history_response
        ]

        self.slack_sdk_hook.get_conversations_history(
            channel_id=channel_id,
            start_timestamp=start_timestamp,
            end_timestamp=end_timestamp
        )

        self.assertEqual(conversation_history_mock.call_count, 2)

    @patch.object(App, 'client')
    @patch.object(App, '__init__')
    def test_join_conversations_method_call(self, slack_bolt_mock, slack_bolt_client_mock):
        conversations_join_mock = Mock()

        slack_bolt_mock.return_value = None
        slack_bolt_client_mock.conversations_join = conversations_join_mock

        self.slack_sdk_hook.join_conversation(
            channel_id="some-channel-id"
        )

        self.assertEqual(conversations_join_mock.call_count, 1)
