require_relative '../spec_helper'

RSpec.describe Admin::FoiAttachments::AnalyzerResultsController, type: :controller do
  render_views

  let(:admin_user) { FactoryBot.create(:admin_user) }

  before { sign_in(admin_user) }

  let(:info_request) { FactoryBot.create(:info_request, :with_plain_incoming) }
  let(:incoming_message) { info_request.incoming_messages.first }
  let!(:attachment) { incoming_message.foi_attachments.first }

  describe 'GET show' do
    context 'when the attachment is a spreadsheet' do
      before do
        attachment.file_blob.update(
          content_type: ExcelAnalyzer::XlsxAnalyzer::CONTENT_TYPE
        )
        allow_any_instance_of(FoiAttachment).to receive(:metadata).and_return(
          {
            "identified": true,
            "excel": {
              "data_model": 0,
              "external_links": 0,
              "hidden_columns": 0,
              "hidden_rows": 0,
              "hidden_sheets": 0,
              "named_ranges": 1,
              "pivot_cache": 4
            },
            "analyzed": true
          }
        )
      end

      it 'shows the re-scan button' do
        get :show, params: { foi_attachment_id: attachment.id }
        expect(response.body).to have_button('Re-scan for hidden data')
      end
    end

    context 'when the attachment is not a spreadsheet' do
      it 'does not show the re-scan button' do
        get :show, params: { foi_attachment_id: attachment.id }
        expect(response.body).not_to have_button('Re-scan for hidden data')
      end
    end

    context 'when ExcelAnalyzer hid the attachment' do
      before do
        attachment.update(
          prominence: 'hidden',
          prominence_reason: ExcelAnalyzer::PROMINENCE_REASON
        )
      end

      it 'shows the re-run PII Badger button' do
        get :show, params: { foi_attachment_id: attachment.id }
        expect(response.body).to have_button('Re-run PII Badger')
      end
    end

    context 'when ExcelAnalyzer did not hide the attachment' do
      it 'does not show the re-run PII Badger button' do
        get :show, params: { foi_attachment_id: attachment.id }
        expect(response.body).not_to have_button('Re-run PII Badger')
      end
    end
  end
end
