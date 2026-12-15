module DataBreachReport
  class ReasonsTemplate
    def initialize(attachment)
      @attachment = attachment
    end

    protected

    attr_reader :attachment

    private

    def metadata
      attachment.metadata
    end
  end

  class HiddenSheets < ReasonsTemplate
    def template
      <<~EOF
        Hidden Sheets

        Data is included in hidden sheets, which may include personal information.

      EOF
    end
  end

  class HiddenColumns < ReasonsTemplate
    def template
      <<~EOF
        Hidden Columns

        Data is included in hidden columns, which may include personal information.

      EOF
    end
  end

  class HiddenRows < ReasonsTemplate
    def template
      <<~EOF
        Hidden Rows

        Data is included in hidden rows, which may include personal information.

      EOF
    end
  end

  class PivotCache < ReasonsTemplate
    def template
      <<~EOF
        Pivot Cache

        Hidden data was cached within the spreadsheet when pivot tables were created. Please check the pivot cache carefully, as it may contain sensitive or personal information.

        The field names of the cached pivot data are:

        #{field_names}

      EOF
    end

    def field_names
      n = metadata.dig(:pii_badger, :pivot_table_cache_field_names)
      n.nil? ? 'none' : n.flatten.uniq
    end
  end

  class NamedRangesExternalLinks < ReasonsTemplate
    def template
      <<~EOF
        Named Ranges and External Links

        The spreadsheet appears to contain data in the workbook’s Named Ranges which are linked to external sources or locations on shared drives. While these links may no longer be active, Microsoft Excel stores a cached copy of previously retrieved data from those external sources.

        This cached data is not necessarily visible within the sheet itself but remains embedded in the file’s structure. As a result, the spreadsheet may unintentionally include information that was not intended for disclosure. We are unable to analyse this data in more detail.

        External workbook links can be accessed by navigating to Data > Queries & Connections.
        Named Ranges can be accessed by navigating to Formulas > Name Manager.

      EOF
    end
  end

  class NamedRanges < ReasonsTemplate
    def template
      <<~EOF
        Named Ranges

        Hidden data was identified within Named Range caches. We are unable to analyse these in more detail.

        Named Ranges can be accessed by navigating to Formulas > Name Manager.

      EOF
    end
  end

  class DataModel < ReasonsTemplate
    def template
      <<~EOF
        Data Model

        Data Models can retain underlying source data that is not visible in the main worksheet. In some cases, this data may include personal information. In our experience data models can contain particularly sensitive information.

        Data Models are accessible via PowerPivot in Excel for Windows.

      EOF
    end
  end

  def self.envelope_to(attachment)
    attachment.info_request.public_body.request_email
  end

  def self.envelope_subject(attachment)
    info_request = attachment.info_request

    "Possible Data Breach: #{info_request.email_subject_request(html: false)}"
  end

  def self.reasons(attachment)
    m = attachment.metadata
    str = ''

    str << HiddenSheets.new(attachment).template if m.dig(:excel, :hidden_sheets) > 0

    str << HiddenColumns.new(attachment).template if m.dig(:excel, :hidden_columns) > 0

    str << HiddenRows.new(attachment).template if m.dig(:excel, :hidden_rows) > 0

    str << PivotCache.new(attachment).template if m.dig(:excel, :pivot_cache) > 0

    if m.dig(:excel, :named_ranges) > 0 && m.dig(:excel, :external_links) > 0
      str << NamedRangesExternalLinks.new(attachment).template
    end

    if m.dig(:excel, :named_ranges) > 0 && m.dig(:excel, :external_links) == 0
      str << NamedRanges.new(attachment).template
    end

    # TODO: Just external links

    str << DataModel.new(attachment).template if m.dig(:excel, :data_model) > 0

    str
  end

  def self.body(attachment, admin_first_name)
    <<~TEMPLATE
      Dear team,

      We found hidden data in a spreadsheet you sent in response to a Freedom of Information request made through WhatDoTheyKnow. We have not published the file, and the requester cannot access it through our site.

      Our reference: EA/#{attachment.info_request.id}-#{attachment.id}
      File name: #{attachment.filename}
      Request Email Address: #{attachment.info_request.incoming_email}
      Received on: #{attachment.incoming_message.sent_at}

      #{reasons(attachment)}

      What we need you to do

      Please check the file with your data protection team, then choose one option.

      Option 1: The hidden data should NOT be released
        1. Create a clean copy containing only the information you intend to disclose.
        2. Check it: in Excel, go to File > Info > Check for Issues > Inspect Document.
        3. Write a NEW email to #{attachment.info_request.incoming_email} and attach only the clean file. Do not forward or reply to this message. Your email may be published.
        4. Separately, email #{AlaveteliConfiguration.contact_email} to tell us you have sent it.

      Option 2: You intended to release all of the data
        Email #{AlaveteliConfiguration.contact_email} ONLY, confirming that you are happy for us to publish the original file.

      Important: please do not copy the request email address into messages to us. Anything sent to the request address (#{attachment.info_request.incoming_email}) will be published on our website, including any quoted emails below your message.

      Thank you for your assistance. If you have any questions or require further clarification, please let us know.

      Kind regards,

      #{admin_first_name}
    TEMPLATE
  end

  def self.report(attachment, admin_first_name = '')
    if ExcelAnalyzer.content_types.include?(
         attachment.file_blob&.content_type
       ) && attachment.metadata
      {
        to: envelope_to(attachment),
        subject: envelope_subject(attachment),
        body: body(attachment, admin_first_name)
      }
    else
      { }
    end
  end
end
