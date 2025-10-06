from github import Github, Repository, GitCommit, GitBlob, GitTree, InputGitTreeElement
from typing import List
import logging


class GithubUtils:
    """
    Container class containing utils for GitHub

    The entire GithubUtils class and functions would be called like this
        github_utils = GithubUtils()
        repo = github_utils.create_github_instance_and_fetch_repo(auth_token=auth, github_repository=github_repo)
        github_utils.create_github_branch(repo, github_branch_name, base_branch)
        gh_commit_pusher = github_utils.GithubCommitPush(repo, commit_msg, f, p, github_branch_name)
        gh_commit_pusher.execute_actions()
        github_utils.create_github_pull_request(repo, github_branch_name, base_branch, pr_title, pr_body)
    """

    def create_github_instance_and_fetch_repo(
        self,
        auth_token,
        github_repository: str = "letsdeel/data",
    ):
        """
        This function creates a GitHub instance and fetches the working repo.
        This must be executed first and the repo param must then be passed into the other functions.
        """
        try:
            """Create a GitHub instance"""
            g = Github(auth_token)

            """Get the repository"""
            repository = g.get_repo(github_repository)

            return repository

        except Exception as e:
            logging.error(f"Error creating github instance and fetching repo: {str(e)}")
            return False

    def get_repo_file_tree(
        self,
        repository: Repository,
        folder_path: str = "",
        branch_name: str = None,
        file_type: str = "",
    ) -> list[str]:
        """
        Returns file paths in a specified folder of a GitHub repository.

        Parameters:
        ----------
        repository : Repository
            The GitHub repository object.
        folder_path : str, optional
            The folder to list file paths from. Defaults to the root ("").
        branch_name : str, optional
            The branch to search in. Defaults to the repository's default branch.
        file_type: str, optional
            The file type to filter. Defaults to all files ("")

        Returns:
        -------
        list[str]
            A list of file paths within the specified folder and branch.
        Example:
        -------
        >>> get_repo_file_tree(repo, folder_path='src/', branch_name='main')
        ['src/file1.py', 'src/file2.py']
        """
        if not branch_name:
            branch_name = repository.default_branch
        tree = repository.get_git_tree(branch_name, recursive=True).tree
        file_paths = [
            item.path
            for item in tree
            if item.type == "blob"
            and item.path.startswith(folder_path)
            and item.path.endswith(file_type)
        ]
        return file_paths

    def create_github_branch(
        self,
        repository: Repository,
        github_branch_name: str = "None",
        base_branch: str = "master",
    ):
        """
        This function creates a GitHub branch in the Deel data repo
        """
        try:
            """Get the base branch"""
            base_branch_ref = repository.get_branch(base_branch)

            """Create a new branch"""
            new_branch_name = "refs/heads/" + github_branch_name
            new_branch_ref = repository.create_git_ref(
                new_branch_name, base_branch_ref.commit.sha
            )

            return new_branch_ref

        except Exception as e:
            logging.error(f"Error creating github branch: {str(e)}")
            return False

    def create_github_pull_request(
        self,
        repository: Repository,
        github_branch_name: str = "None",
        base_branch: str = "master",
        pull_request_title: str = "None",
        pull_request_body: str = "None",
    ):
        """
        This function creates a GH pull request, and can be called like the below:
        create_github_pull_request(repo, github_branch_name, base_branch, pr_title, pr_body)
        """
        try:
            pull_request = repository.create_pull(
                title=pull_request_title,
                body=pull_request_body,
                base=base_branch,
                head=github_branch_name,
            )

            return pull_request

        except Exception as e:
            logging.error(f"Error creating pull request: {str(e)}")
            return False

    class GithubCommitPush:
        """
        This class creates a local commit from a list of filenames and a list of paths. It then pushes the commit to
         the specified repository and branch.
         The class contains a function called execute_actions that will run the entire flow. Use this class like below:
         gh_commit_pusher = GithubCommitPush(repo, commit_msg, file_name_list, file_path_list, github_branch_name)
         gh_commit_pusher.execute_actions()
        """

        def __init__(
            self,
            repository: Repository,
            commit_message: str,
            filenames: List[str],
            path_list: List[str],
            gh_branch_name: str,
        ):

            self.repository = repository
            self.commit_message = commit_message
            self.filenames = filenames
            self.path_list = path_list
            self.gh_branch_name = gh_branch_name

        def create_blobs(self) -> List[GitBlob.GitBlob]:
            """
            This function creates a GitBlob for each filename in the filenames list. Each GitBlob contains a sha that
            is passed to the create_tree function to sign each file committed.
            """
            blobs = []

            try:
                for file_path in self.filenames:
                    with open(file_path, "r") as file:
                        content = file.read()
                        blob = self.repository.create_git_blob(
                            content=content, encoding="utf-8"
                        )

                        blobs.append(blob)

                return blobs

            except Exception as e:
                logging.error(f"create_blobs error: {str(e)}")
                return False

        def create_tree(self, sha_list: list[GitBlob]) -> GitTree.GitTree:
            """
            This function creates a GitTree element per filename and
            then returns a single base_tree with all GitTree elements.
            """
            tree_elements = []

            try:
                for i in range(len(self.path_list)):
                    path = self.path_list[i]
                    sha = sha_list[i].sha

                    element = InputGitTreeElement(
                        path=path, mode="100644", type="blob", sha=sha
                    )

                    tree_elements.append(element)

                return self.repository.create_git_tree(
                    tree=tree_elements,
                    base_tree=self.repository.get_git_tree(sha=self.gh_branch_name),
                )

            except Exception as e:
                logging.error(f"create_tree error: {str(e)}")
                return False

        def get_parents(self) -> List[GitCommit.GitCommit]:
            """
            This functions gets the parent commit for the specified repo + branch. It returns a list of parent commits,
            with their sha, to sign the commit.
            """
            try:
                parent_commit = self.repository.get_git_commit(
                    self.repository.get_branch(self.gh_branch_name).commit.sha
                )
                parent_list = [parent_commit]

                return parent_list

            except Exception as e:
                logging.error(f"get_parents error: {str(e)}")
                return False

        def create_commit(
            self, tree_sha: str, parent_commit: List[GitCommit.GitCommit]
        ) -> GitCommit.GitCommit:
            """
            This creates the commit object on top of the current branch head, using the base_tree object.
            """
            try:
                commit = self.repository.create_git_commit(
                    message=self.commit_message,
                    tree=self.repository.get_git_tree(sha=tree_sha),
                    parents=parent_commit,
                )

                return commit

            except Exception as e:
                logging.error(f"create_commit error: {str(e)}")
                return False

        def push_commit(self, gh_commit: GitCommit.GitCommit):
            """
            This function pushes the commit object to the specified repository + branch.
            """
            try:
                get_git_ref = self.repository.get_git_ref(
                    ref=f"heads/{self.gh_branch_name}"
                )

                get_git_ref.edit(sha=gh_commit.sha)

                return logging.info(
                    f"Commit pushed successfully to {self.gh_branch_name}"
                )

            except Exception as e:
                logging.error(f"push_commit error: {str(e)}")
                return False

        def execute_actions(self):
            """
            This function executes the other functions in the GithubCommitPush class, making this easier to use.
            """
            try:
                blobs = self.create_blobs()
                tree = self.create_tree(blobs)
                parents = self.get_parents()
                commit = self.create_commit(tree.sha, parents)
                self.push_commit(commit)

                return logging.info("Successful commit and push")

            except Exception as e:
                logging.error(f"execute_actions error: {str(e)}")
                return False
