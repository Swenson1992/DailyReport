editor = UE.getEditor('content')

# ViewModel---------------------------------------------------------------
WriteReportViewModel = ->
  self = @
  self.dateTxt = ko.observable(null)
  self.validDateTxt = ko.computed(->
    dateStr = $.trim(self.dateTxt())
    /^\d{4}-\d{1,2}-\d{1,2}$/.test(dateStr))

  self

# 初始化 ---------------------------------------------------------------
init = ->
  $("#dateTxt").datepicker();
  $("#dateTxt").datepicker("option", "dateFormat", "yy-mm-dd")

  reportvm = new WriteReportViewModel()
  ko.applyBindings(reportvm)

  getDateStr = (date)->
    today = new Date()
    year = date.getFullYear()
    month = date.getMonth() + 1
    date = date.getDate()
    return "#{year}-#{month}-#{date}"

  dateStr =  getDateStr(new Date())
  reportvm.dateTxt(dateStr)
  #console.log $("#dateTxt").datepicker("getDate")

  $("#reportSubmitBtn").click((event)->
    return unless reportvm.validDateTxt()
    dateStr = getDateStr($("#dateTxt").datepicker("getDate"))
    data = {date:dateStr, content:editor.getContent()}
    ReportModel.createReport(data, (response)->
      return if response.state == 0
      window.location.href = "/show"))

init()