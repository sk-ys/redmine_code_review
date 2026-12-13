# Code Review plugin for Redmine
# Copyright (C) 2009-2023  Haruyuki Iida
#
# This program is free software; you can redistribute it and/or
# modify it under the terms of the GNU General Public License
# as published by the Free Software Foundation; either version 2
# of the License, or (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program; if not, write to the Free Software
# Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA  02110-1301, USA.
require File.expand_path(File.dirname(__FILE__) + "/../test_helper")

class CodeReviewIssuePatchTest < ActiveSupport::TestCase
  fixtures :code_reviews, :projects, :users, :repositories, :changesets,
    :changes, :issues, :issue_statuses, :enumerations, :issue_categories,
    :trackers, :projects_trackers, :attachments

  def test_code_review_project_id_synced_when_issue_moved
    # Create a CodeReview linked to an issue in project 1
    review = CodeReview.new
    review.project_id = 1
    review.change_id = 1
    review.updated_by_id = 1
    review.subject = "Test Review"
    review.action_type = "diff"
    review.line = 20

    issue = Issue.new
    issue.project_id = 1
    issue.tracker_id = 1
    issue.author_id = 1
    issue.status_id = 1
    issue.subject = "Test Issue"
    issue.save!

    review.issue = issue
    review.user_id = issue.author_id
    review.save!

    # Verify initial state
    assert_equal(1, review.project_id)
    assert_equal(1, review.issue.project_id)

    # Move the issue to project 3
    issue.project_id = 3
    issue.save!

    # Verify the CodeReview project_id is synchronized
    review.reload
    assert_equal(3, review.project_id, "CodeReview project_id should be synced when issue is moved")
    assert_equal(3, review.issue.project_id)
  end

  def test_code_review_project_id_synced_on_direct_assignment
    review = CodeReview.find(1)
    original_project_id = review.project_id
    original_issue_project_id = review.issue.project_id

    # Verify initial state
    assert_equal(original_project_id, original_issue_project_id)

    # Move the issue to a different project
    new_project_id = original_project_id == 1 ? 3 : 1
    review.issue.project_id = new_project_id
    review.issue.save!

    # Verify the CodeReview project_id is synchronized
    review.reload
    assert_equal(new_project_id, review.project_id, "CodeReview project_id should be synced when issue project is changed")
  end
end
