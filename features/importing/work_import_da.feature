# The tests are flaky in CI but can be run locally by removing the wip tag
@wip
@works @import
Feature: Import Works from deviantart
  In order to have an archive full of works
  As an author
  I want to create new works by importing them from deviantart

  @import_da_title_link
  Scenario: Creating a new art work from a deviantart title link with automatic metadata
    Given basic tags
      And I am logged in as "cosomeone"
    When I go to the import page
      And I fill in "urls" with "http://bingeling.deviantart.com/art/Flooded-45971613"
      And I select "English" from "Choose a language"
      And I press "Import"
    Then I should see "Preview"
      And I should see an image within "#chapters"
      And I should see "Published:2007-01-04"
      And I should see "Flooded" within "h2.title"
      And I should not see "bingeling" within "h2.title"
      And I should see "done with Photoshop 7" within "div.notes"
      And I should see "but they were definitely helpful" within "div.notes"
      But I should not see "Description" within "div.notes"
      And I should not see "deviant"
      And I should not see "Add to Favourites"
      And I should not see "Comment" within "#chapters"
    When I press "Post"
    Then I should see "Work was successfully posted."
    When I am on cosomeone's user page
    Then I should see "Flooded"

  @import_da_fic
  Scenario: Creating a new fic from deviantart import
    Given basic tags
      And I am logged in as "cosomeone"
    When I go to the import page
      And I fill in "urls" with "http://cesy12.deviantart.com/art/AO3-testing-text-196158032"
      And I select "English" from "Choose a language"
      And I press "Import"
    Then I should see "Preview"
      And I should see "Published:2011-02-04"
      And I should see "AO3 testing text" within "h2.title"
      And I should not see "cesy12" within "h2.title"
      And I should see "This is the description of the story above." within "div.notes"
      But I should not see "Description" within "div.notes"
      And I should see "This is a text, like a story or something."
      And I should see "Complete with some paragraphs."
      And I should not see "deviant"
      And I should not see "AO3 testing text" within "#chapters"
      And I should not see "Add to Favourites"
      And I should not see "Comment" within "#chapters"
    When I press "Post"
    Then I should see "Work was successfully posted."
    When I am on cosomeone's user page
    Then I should see "AO3 testing text"
