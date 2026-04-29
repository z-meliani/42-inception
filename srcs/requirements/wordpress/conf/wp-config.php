<?php
/**
 * The base configuration for WordPress
 *
 * The wp-config.php creation script uses this file during the installation.
 * You don't have to use the website, you can copy this file to "wp-config.php"
 * and fill in the values.
 *
 * This file contains the following configurations:
 *
 * * Database settings
 * * Secret keys
 * * Database table prefix
 * * ABSPATH
 *
 * @link https://developer.wordpress.org/advanced-administration/wordpress/wp-config/
 *
 * @package WordPress
 */

/**
 * Load Docker secret file into an associative array.
 * Die with explicit message if anything goes wrong.
 *
 * @param string $envFile Environment variable pointing to the secrets file (e.g., 'DB_USER_FILE')
 * @return array Key-value pairs from the file
 */
function getenv_file(string $envFile): array {
	$envFilePath = getenv($envFile);
	if (!$envFilePath) {
		die("Error: '$envFile' env variable is not set <br>");
	}

	if (!is_readable($envFilePath)) {
		die("Error: '$envFile' does not exist or is not readable <br>");
	}

	$dict = parse_ini_file($envFilePath);
	if (!is_array($dict)) {
		die("Error: Failed to parse '$envFilePath' file <br>");
	}

	return $dict;
}

$db_env=getenv_file('DB_USER_FILE');

// ** Database settings - You can get this info from your web host ** //
/** The name of the database for WordPress */
define( 'DB_NAME', getenv('WORDPRESS_DB_NAME') ?? '');
if (!DB_NAME) {
	die("Error: 'WORDPRESS_DB_NAME' env variable is not set <br>");
}

/** Database username */
define( 'DB_USER', $db_env['MYSQL_USER'] ?? '');
if (!DB_USER) {
	die("Error: 'MYSQL_USER' env variable not set <br>");
}

/** Database password */
define( 'DB_PASSWORD', $db_env['MYSQL_PASSWORD'] ?? '');
if (!DB_PASSWORD) {
	die("Error: 'MYSQL_PASSWORD' env variable not set <br>");
}

/** Database hostname */
define( 'DB_HOST', (getenv('WORDPRESS_DB_HOST')) ?? '');
if (!DB_HOST) {
	die("Error: 'WORDPRESS_DB_HOST' env variable not set <br>");
}

/** Database charset to use in creating database tables. */
define( 'DB_CHARSET', 'utf8mb4');

/** The database collate type. */
define( 'DB_COLLATE', '');

/** Wordpress site url */
define( 'WP_HOME', ('https://' . getenv('DOMAIN_NAME')));
define( 'WP_SITEURL', ('https://' . getenv('DOMAIN_NAME')));

/**#@+
 * Authentication unique keys and salts.
 *
 * Change these to different unique phrases! You can generate these using
 * the {@link https://api.wordpress.org/secret-key/1.1/salt/ WordPress.org secret-key service}.
 *
 * You can change these at any point in time to invalidate all existing cookies.
 * This will force all users to have to log in again.
 *
 * @since 2.6.0
 */
define('AUTH_KEY',         '>yqQZ8)9s7k7TF+DS?I&&#r_-&EoZXu=Tjh9h-c6fA8Bsix`?g`4nB]cJD~NAt#u');
define('SECURE_AUTH_KEY',  'y?HsA| =&KHLN>Q6Tt1Y/mlxgl+zC}rd=4ODi|ot(,$Sjv4NcB4ctPP%h,#-c9o4');
define('LOGGED_IN_KEY',    'z4%%(qu%,/-=srN 32mF5.^SHZQGyJA2bh,J3:C^~_-OEGMe6G@9 E/&ReEK`DCV');
define('NONCE_KEY',        'pQRiyqM? <-exM0*Z.rj`@|fE`nNbtG7br]h4Cdu@}5j|op??rD},N<%lVlGXJ}[');
define('AUTH_SALT',        '&.PZv01)B hE6wj$}r9{%)t]R/;#ngH<$6%m3/BXf.K+yF9k5M{.[H,{K+-y-(Jb');
define('SECURE_AUTH_SALT', '6bQzVuA/c>}Dx5<i3|):|g8/SP1Bi!1W<39)c~rocPa}BoV8d19X#0K)h3{U4, Q');
define('LOGGED_IN_SALT',   'rscC3zlDk&m2K%E O=$e%|eU&L/Kt|M-~3<<*,n,v0PTjLLj?,MdW#$LAS!||0gQ');
define('NONCE_SALT',       ':|yvCor+,-n0q<?_C;/L+j0C5HM<?mV#}_iw5A4aM%-qT%4)}i4{N&_$zN_du~J=');

/**#@-*/

/** Wordpress database tables prefix */
$table_prefix = 'wp_';

/**
 * For developers: WordPress debugging mode.
 *
 * Change this to true to enable the display of notices during development.
 * It is strongly recommended that plugin and theme developers use WP_DEBUG
 * in their development environments.
 *
 * For information on other constants that can be used for debugging,
 * visit the documentation.
 *
 * @link https://developer.wordpress.org/advanced-administration/debug/debug-wordpress/
 */
define( 'WP_DEBUG', false );


/* Add any custom values between this line and the "stop editing" line. */

/** Detect SSL behind proxy */
// if (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && $_SERVER['HTTP_X_FORWARDED_PROTO'] === 'https') {
// 	$_SERVER['HTTPS'] = 'on';
// }


/* That's all, stop editing! Happy publishing. */

/** Absolute path to the WordPress directory. */
if ( ! defined( 'ABSPATH' ) ) {
	define( 'ABSPATH', __DIR__ . '/' );
}

/** Sets up WordPress vars and included files. */
require_once ABSPATH . 'wp-settings.php';