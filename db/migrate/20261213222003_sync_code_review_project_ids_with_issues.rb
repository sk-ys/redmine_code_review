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

class SyncCodeReviewProjectIdsWithIssues < ActiveRecord::Migration[5.2]
  def change
    reversible do |dir|
      dir.up do
        # Sync code_review.project_id with the linked issue's project_id
        # This handles cases where an issue was moved to another project
        # before the fix that auto-syncs project_id on issue move
        execute <<-SQL
          UPDATE code_reviews
          SET project_id = (SELECT project_id FROM issues WHERE issues.id = code_reviews.issue_id)
          WHERE issue_id IS NOT NULL
            AND project_id != (SELECT project_id FROM issues WHERE issues.id = code_reviews.issue_id)
        SQL
      end

      dir.down do
        # Down migration: no-op since we cannot reliably restore the original project_id
        # The migration only corrects data consistency issues
      end
    end
  end
end
