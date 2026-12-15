crypto = require('crypto');
reportModel = require('../models/reportModel')
userModel = require('../models/usersModel')
utils = require('../utils')
{Response} = require('../vo/Response')

exports.index = (req, res) ->
  return unless utils.authenticateUser(req,res)
  res.redirect("/show")

exports.writeIndex = (req, res) ->
  return unless utils.authenticateUser(req,res)
  showPage(req, res, "write")

exports.settingMobile = (req, res) ->
  return unless utils.authenticateUser(req,res)
  res.render("mobile/settings", {'title':"设置", layout:"mobile/layout"})

exports.writeIndexMobile = (req, res) ->
  return unless utils.authenticateUser(req,res)
  showPage(req, res, "mobile/write", {'title':"写日报", layout:"mobile/layout", "currentDateStr": getDateStr(new Date())})

getDateStr = (date)->
  today = new Date()
  year = date.getFullYear()
  month = date.getMonth() + 1
  date = date.getDate()
  return "#{year}-#{month}-#{date}"

exports.write = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.session.userId
  dateStr = req.body.date
  content = req.body.content

  unless typeof dateStr is "string" and /^\d{4}-\d{1,2}-\d{1,2}$/.test(dateStr) and typeof content is "string" and content.trim()
    return res.send(new Response(0, "日期格式不正确或者内容为空"))

  try
    reportModel.createReport(userId, content, dateStr, (response)->
      res.send(response))
  catch error
    res.send(new Response(0,"日期格式不正确或者内容为空"))

exports.showIndex = (req, res) ->
  return unless utils.authenticateUser(req,res)
  showPage(req, res, "show")

exports.showIndexMobile = (req, res) ->
  return unless utils.authenticateUser(req,res)
  showPage(req, res, "mobile/show", {'title':"我的日报", layout:"mobile/layout"})

showPage = (req, res, pageTitle, data=null) ->
  userId = req.session.userId
  data = {} unless data
  data["hasSubordinate"] = false
  data["isLoginUser"] = utils.isLoginUser(req)
  data["isAdmin"] = utils.isAdmin(req)
  userModel.hasSubordinate(userId, (result)->
    if result
      data["hasSubordinate"] = true
    res.render(pageTitle, data))

exports.showsubordinateIndex = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.session.userId
  userModel.hasSubordinate(userId, (result)->
    if result
      res.render("showsubordinate", {hasSubordinate:true, isLoginUser:utils.isLoginUser(req),isAdmin:utils.isAdmin(req)})
    else
      res.send(new Response(0,'您还没有下属，不需要访问该页面')))

exports.subordinateIndexMobile = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.session.userId
  userModel.hasSubordinate(userId, (result)->
    if result
      res.render("mobile/showsubordinate", {title:"下属日报", layout:"mobile/layout", hasSubordinate:true, isLoginUser:utils.isLoginUser(req),isAdmin:utils.isAdmin(req)})
    else
      res.send(new Response(0,'您还没有下属，不需要访问该页面')))


isPositiveInteger = (value) ->
  return false unless typeof value is "number" or (typeof value is "string" and /^\d+$/.test(value))
  number = Number(value)
  Number.isSafeInteger(number) and number >= 1

exports.getReports = (req, res) ->
  return unless utils.authenticateUser(req,res)

  #第几页
  page =  req.body.page
  userId = req.body.userId
  #没有userId表示访问自己的日报
  userId = req.session.userId unless userId

  #每页显示条数
  numOfPage =  req.body.numOfPage
  unless isPositiveInteger(page) and isPositiveInteger(numOfPage)
    return res.send(new Response(0, "页数和每页显示条数为非负数"))

  try
    reportModel.getReports(userId, page, numOfPage, (response)->
      res.send(response))
  catch error
    res.send(new Response(0,"页数和每页显示条数为非负数"))

exports.getReportNum = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.body.userId
  #没有userId表示访问自己的日报
  userId = req.session.userId unless userId

  reportModel.getReportNum(userId, (response)->
    res.send(response))

exports.delete = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.session.userId
  reportId =  req.body.reportId
  reportModel.deleteReport(userId, reportId, (response)->
    res.send(response))


exports.getSubordinateUserAndDepartment = (req, res) ->
  return unless utils.authenticateUser(req,res)
  userId = req.session.userId
  reportModel.getSubordinateUserAndDepartment(userId, (response)->
    res.send(response))