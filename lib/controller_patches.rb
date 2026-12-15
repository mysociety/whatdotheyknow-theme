# Please arrange overridden classes alphabetically.
Rails.application.config.after_initialize do
  class Admin::FoiAttachments::AnalyzerResultsController < AdminController
    before_action :set_foi_attachment, :set_incoming_message, :set_info_request
    before_action :check_info_request

    def show
      pii_badger_results = @foi_attachment.metadata[:pii_badger]
      metadata = @foi_attachment.metadata.except(:pii_badger)

      @formatted_metadata = JSON.pretty_generate(metadata)
      @formatted_badger_results = JSON.pretty_generate(pii_badger_results)
      @breach_report = DataBreachReport.report(
        @foi_attachment,
        current_user.name.split(' ')[0]
      )
    end

    private

    def set_foi_attachment
      @foi_attachment = FoiAttachment.find(params[:foi_attachment_id])
    end

    def set_incoming_message
      @incoming_message = @foi_attachment&.incoming_message
    end

    def set_info_request
      @info_request = @incoming_message&.info_request
    end

    def check_info_request
      return if can? :admin, @info_request

      raise ActiveRecord::RecordNotFound
    end
  end

  class LearnController < ApplicationController
    def index; end
    def understanding_rights; end
    def how_to_make_requests; end
    def effective_requests; end
    def privacy_anonymity; end
    def request_refused_delayed; end
    def foi_myths; end
  end

  class RulesController < ApplicationController
    def welcome; end
  end

  class NewsletterController < ApplicationController
    def index; end
  end
end

Rails.configuration.to_prepare do
  Admin::CensorRulesController.class_eval do
    before_action :block_global_censor_rule_creation, only: [:create]

    private

    def block_global_censor_rule_creation
      raise NotImplementedError if @censor_rule.global?
    end
  end

  # Require administrators to have authenticator-app (TOTP) two factor enabled.
  AdminController.require_two_factor_auth = true

  HelpController.class_eval do
    prepend VolunteerContactForm::ControllerMethods
    prepend DataBreach::ControllerMethods

    before_action :set_history, except: [:index, :report_a_data_breach_handle_form_submission]

    # About WhatDoTheyKnow
    def principles; end
    def how; end

    # Using WhatDoTheyKnow
    def beginners; end
    def reasons; end
    def authorities; end
    def responses; end
    def classifying; end
    def using; end
    def accessing_information; end
    def account_management; end

    # Access to Information Help
    def about_foi; end
    def about_foisa; end
    def environmental_information; end
    def exemptions; end
    def commercial_interests_exemptions; end
    def no_response; end
    def appeals; end
    def glossary; end
    def books; end

    # Rules & Complaints
    def house_rules; end
    def complaints; end
    def removing_information; end

    # Your Privacy
    def search_engines; end

    # Information Officers
    def ico_officers; end

    # Learn More
    def volunteers; end

    # UNLISTED IN SIDEBAR
    def authority_performance_tracking; end

    private

    def set_history
      @history ||= HelpPageHistory.new(
        lookup_context.find_template("#{controller_path}/#{action_name}")
      )
    end

    def set_recaptcha_required
      @recaptcha_required =
        AlaveteliConfiguration.contact_form_recaptcha &&
        request_from_foreign_country?
    end

    def request_from_foreign_country?
      country_from_ip != AlaveteliConfiguration.iso_country_code
    end
  end

  RequestController.class_eval do
    before_action :check_spam_terms, only: [:new]

    def check_spam_terms
      return true unless params[:outgoing_message]
      return true unless params[:outgoing_message][:body]

      if spammer?(params[:outgoing_message][:body])
        # if they're signed in, ban them and redirect them to their profile
        # so that they can see they've been banned
        # otherwise, just prevent the form submission
        if @user
          msg = "Blocked user for use of spam terms, " \
                "email: #{@user.email}, " \
                "name: '#{@user.name}'"
          Rails.logger.warn(msg)

          @user.update!(ban_text: 'Account closed', closed_at: Time.zone.now)
          clear_session_credentials
          redirect_to show_user_path(@user.url_name)
        else
          msg = "Prevented unauthenticated user submitting spam term."
          Rails.logger.warn(msg)

          redirect_to root_path
          true
        end
      else
        true
      end
    end

    def spammer?(text)
      AlaveteliSpamTermChecker.new.spam?(text)
    end
  end

  Users::ConfirmationsController.class_eval do
    module RulesConfirmation
      def confirm
        if !@force_confirm && post_redirect.circumstance == 'normal'
          session[:post_redirect_token] = post_redirect.token
          redirect_to(welcome_path) && return
        end

        super
      end

      def force_confirm
        @force_confirm = true
        confirm
      end

      private

      def post_redirect
        @post_redirect ||= (
          if params[:email_token]
            PostRedirect.find_by(email_token: params[:email_token])
          else
            PostRedirect.find_by(token: session[:post_redirect_token])
          end
        )
      end
    end

    prepend RulesConfirmation
  end

  Users::MessagesController.class_eval do
    private

    def set_recaptcha_required
      @recaptcha_required =
        AlaveteliConfiguration.user_contact_form_recaptcha &&
        request_from_foreign_country?
    end

    def request_from_foreign_country?
      country_from_ip != AlaveteliConfiguration.iso_country_code
    end
  end
end
