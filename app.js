/**
 * Module dependencies.
 */

var express = require('express')
  , http = require('http')
  , bodyParser = require('body-parser')
  , handlebars = require('express-handlebars')
  , routeProfile = require('./routes/routeProfile')
  , path = require('path')
  , redis = require("redis")
  , redisConfig = require('./config')
  , session = require('express-session')
  , redisStore = require('connect-redis')(session)
  , appport = redisConfig.app.port
  , sessiondbconfig = redisConfig.sessiondb;

var app = express();
var views = path.join(__dirname, 'views');
var sessionClient = redis.createClient({
  host: sessiondbconfig.host,
  port: sessiondbconfig.port,
  password: sessiondbconfig.pass || undefined,
  db: sessiondbconfig.db
});
sessionClient.on('error', function(err) {
  console.error(err);
});
var jquery = require.resolve('jquery/dist/jquery.min.js');
var jqueryMigrate = require.resolve('jquery-migrate/dist/jquery-migrate.min.js');

// all environments
app.set('port', appport || process.env.PORT || 3000);
app.set('views', views);
app.engine('hbs', handlebars.engine({ extname: '.hbs', defaultLayout: false, layoutsDir: views }));
app.set('view engine', 'hbs');
app.use(require('morgan')('dev'));
app.use(require('compression')());
app.get('/js/jquery.min.js', function(req, res) {
  res.sendFile(jquery);
});
app.get('/js/jquery-migrate.min.js', function(req, res) {
  res.sendFile(jqueryMigrate);
});
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));
app.use(require('method-override')());
app.use(require('cookie-parser')());
app.use(session({
  store: new redisStore({ client: sessionClient, prefix: 'sess', ttl: 3600, disableTouch: true }),
  secret: 'iamwaltershe',
  resave: true,
  saveUninitialized: true
}));
app.use(express.static(path.join(__dirname, 'public')));

// development only
if ('development' == app.get('env')) {
  app.use(require('errorhandler')());
}

routeProfile.createRoutes(app);

http.createServer(app).listen(app.get('port'), function(){
  console.log('Express server listening on port ' + app.get('port'));
});
