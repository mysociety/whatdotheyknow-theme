# Here you can override or add to the pages in the core website
Rails.application.routes.draw do
  get '/learn' => 'learn#index', :as => :learn

  # REGIONS

  get '/england' => redirect('/body?tag=england', status: 302)
  get '/london' => redirect('/body?tag=london', status: 302)
  get '/scotland' => redirect('/body?tag=scotland', status: 302)
  get '/cymru' => redirect('/cy/body?tag=wales', status: 302)
  get '/wales' => redirect('/body?tag=wales', status: 302)
  get '/ni' => redirect('/body?tag=ni', status: 302)
  get '/northern-ireland' => redirect('/body?tag=ni', status: 302)

  # DONATE

  get "/donate" => redirect("https://www.mysociety.org/donate/support-whatdotheyknow-and-mysociety"),
      as: :donate_to_mysociety

  # HELP

  # About WhatDoTheyKnow
  get '/help/principles' => 'help#principles',
      as: :help_principles

  get '/help/how' => 'help#how',
      as: :help_how

  # Using WhatDoTheyKnow

  get '/help/beginners' => 'help#beginners',
      as: :help_beginners

  get '/help/reasons' => 'help#reasons',
      as: :help_reasons

  get '/help/authorities' => 'help#authorities',
      as: :help_authorities

  get '/help/responses' => 'help#responses',
      as: :help_responses

  get '/help/classifying' => 'help#classifying',
      as: :help_classifying

  get '/help/using' => 'help#using',
      as: :help_using

  get '/help/accessing_information' => 'help#accessing_information',
      as: :help_accessing_information

  get '/help/account_management' => 'help#account_management',
      as: :help_account_management

  # Access to Information Help

  get '/help/about_foi' => 'help#about_foi',
      as: :help_about_foi

  get '/help/about_foisa' => 'help#about_foisa',
      as: :help_about_foisa

  get '/help/environmental_information' => 'help#environmental_information',
      as: :help_environmental_information

  get '/help/exemptions' => 'help#exemptions',
      as: :help_exemptions

  get '/help/commercial_interests_exemptions' => 'help#commercial_interests_exemptions',
      as: :help_commercial_interests_exemptions

  get '/help/no_response' => 'help#no_response',
      as: :help_no_response

  get '/help/appeals' => 'help#appeals',
      as: :help_appeals

  get '/help/glossary' => 'help#glossary',
      as: :help_glossary

  get '/help/books' => 'help#books',
      as: :help_books

  # Rules & Complaints

  get '/help/house_rules' => 'help#house_rules',
      as: :help_house_rules

  get '/help/complaints' => 'help#complaints',
      as: :help_complaints

  get '/help/removing_information' => 'help#removing_information',
      as: :help_removing_information

  # Your Privacy

  get '/help/search_engines' => 'help#search_engines',
      as: :help_search_engines

  # Information Officers

  get '/help/ico_officers' => 'help#ico_officers',
      as: :help_ico_officers

  # Learn More

  get '/help/volunteers' => 'help#volunteers',
      as: :help_volunteers

  # Unlisted in sidebar

  get '/help/authority_performance_tracking' => 'help#authority_performance_tracking',
      as: :help_authority_performance_tracking

  # HELP DATA BREACH

  get '/help/report-a-data-breach' => 'help#report_a_data_breach',
      as: :help_report_a_data_breach
  post '/help/report-a-data-breach' => 'help#report_a_data_breach_handle_form_submission',
      as: :help_report_a_data_breach_handle_form_submission
  get '/help/report-a-data-breach/thank-you' => 'help#report_a_data_breach_thank_you',
      as: :help_report_a_data_breach_thank_you

  # HELP REDIRECTS

  get "/help/ico-guidance-for-authorities" => redirect("https://ico.org.uk/media/for-organisations/documents/2021/2618998/how-to-disclose-information-safely-20201224.pdf"),
      as: :ico_guidance

  get "/help/microsoft-hidden-data" => redirect("http://support.microsoft.com/en-us/office/remove-hidden-data-and-personal-information-by-inspecting-documents-presentations-or-workbooks-356b7b5d-77af-44fe-a07f-9aa4d085966f#ID0EBBD=Excel"),
      as: :excel_guidance

  get "/help/ico-anonymisation-code" => redirect("https://ico.org.uk/media/1061/anonymisation-code.pdf"),
     as: :ico_anonymisation_code

  # LEARN

  get '/learn/understanding_rights' => 'learn#understanding_rights',
      as: :learn_understanding_rights

  get '/learn/how_to_make_requests' => 'learn#how_to_make_requests',
      as: :learn_how_to_make_requests

  get '/learn/effective_requests' => 'learn#effective_requests',
      as: :learn_effective_requests

  get '/learn/privacy_anonymity' => 'learn#privacy_anonymity',
      as: :learn_privacy_anonymity

  get '/learn/request_refused_delayed' => 'learn#request_refused_delayed',
      as: :learn_request_refused_delayed

  get '/learn/foi_myths' => 'learn#foi_myths',
      as: :learn_foi_myths

  # WELCOME

  get '/welcome' => 'rules#welcome',
      as: :welcome

  get '/newsletter' => 'newsletter#index', as: :newsletter

  post '/welcome' => 'users/confirmations#force_confirm'

  # ANALYZER

  get '/admin/attachments/:foi_attachment_id/analyzer' =>
         'admin/foi_attachments/analyzer_results#show',
       as: :admin_foi_attachment_analyzer_results

  # Re-run ExcelAnalyzer analysis on an attachment from the admin UI
  post '/admin/attachments/:foi_attachment_id/scan' =>
         'excel_analyzer/scans#create',
       as: :admin_foi_attachment_scan

  # Re-run PII Badger on an attachment that ExcelAnalyzer hid
  post '/admin/attachments/:foi_attachment_id/pii_badger' =>
         'excel_analyzer/scans#pii_badger',
       as: :admin_foi_attachment_pii_badger
end
