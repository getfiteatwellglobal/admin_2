
import 'package:googleapis_auth/auth_io.dart';

class GetServerKey {
  Future<String> getServerKeyToken() async {
    final scopes = [
      "https://www.googleapis.com/auth/userinfo.email",
      "https://www.googleapis.com/auth/firebase.database",
      "https://www.googleapis.com/auth/firebase.messaging",
    ];

    final client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson({
          "type": "service_account",
          "project_id": "get-fit-eat-well-70ea0",
          "private_key_id": "63276f5ee293d2d9675813d9560bb767af0ba603",
          "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQCfTsWBfFYjD+yB\ni5fSbF9HYHS/5TBZSC1o/szCwVoBvN5JdQPdShow89vuoaX3Sy1/WHG/suSVp1Tu\niQlAi/axD5foqXVRJRdMLnauslNxJAUdAGNVBuKED6gkDSsFohrM9R5NYgfP8ZjS\nIzsOyD/jAkNYvLGbgnh/Xjyp/cdLsLdzMwU0/dq2uU1fD4ykVMChmbXX/1ZBejSf\nvK8GUb+g7Ow0NlgM8W4elSuXSitSs9ao7u5HFUoNYg6WU7jjRsecLWin8rDpdLlR\nB61Xi8xaARVKM9f3xVoj88rMBhwcIlUpGeRONu7oiIygb4OyqYlWiYQ32NKJWwRS\nitUUt0MdAgMBAAECggEAAJqlQZVJiHkZSFvCVH22TnJHuVcVA44JmDwgimHmJZsi\noXWPBqgu+u6cprVkncENF/wJ7qslt8ZeLJ2G0TRy2vGfLnl/ExdmMECubFzmxVBn\n4OQq5uz7pozPRJFZHrB0qXEiRL8QsMfNPN7ZNewafmQHoKgMtVzcEMGTvHqp6XUL\n5rHBTHQxA82D+bIiUN+7cPatg2xOOMgIBcHRd+wobE+7QZVgE2XQEED+g+63CIp/\ny+5YB+4iQEtAW1Q7AZKObvEmOvbHiKFc4bjZJWGHG0WX3mB7vd9eWfDDBq5H/O9s\n43ZH4k283N8W826ZBdaIJHRVms60vJR+bKIfnwa4+QKBgQDWupgsdEDOFy/K/Oe5\nuVkPFWvWmpFtTXVq4zefmgz1SoAIHRyREXwYw2PqL7Y3cqB3HQJ4v2ecS3bHC3kP\nuU0rHuF8ftHhZ3MbkIrwjQB6X6tZ4K1P29fRz/qrs1B+dpq26Lps6TY+yxvrK4z/\nVq+bY4IN0uh8E6MikeMy/D63aQKBgQC97UNBg1IoA3DeFJY1I9xUeYB9ga2auIZ+\nCx760UzJKtdXgikHRKnZSqafIuLOH0XIsR8JN/4J1R78h5zQcDeVuMAjOsPnpkP/\njS9t9V+KTUzLX4xenFwp6XuzWPKi+p37/KBzIC1jd1PrOTv22x3k1uiL8TguSMry\nb0+Z8g0LlQKBgD1LvqzR8r3h+I6lazClLDsWDlaQgPsGpYIBops4yoIq5ilqxgDT\nUO1wuVDcldN2MUBPU6lMWjNPh3SCXeiTKOgqRIvZV+hUM5Omy0KnvX8xWCSr8k1d\noFoQWKoy4cN37+pOvQjh+c4rBKk5IWKySCa/XRy9HAhvQp5XrtebEfwhAoGAGFHx\ncsomEwmdwlJQia114TtNwMSCPnWygyFZbjSu6HOb75CzQEMCnNh6TZZiBJLslK5Z\nkwygcxHfTebvpaE4/OsTb29u9pLL0kV59VKeUU9krgYmK1dKVfOX63dQWp5M7J+E\nzDkqlroI/O3vR8T3Jv59+K2CzCp2EmU+hDACi6ECgYAS6YqrOSZuvgo3QZsE52X1\nGrl6MzP9ROnKy9pm7jcxIB9wszYSZyd3YiBPjnwHRKHeKDt9tb5/Yn5EcHbo+Gh5\nh+KWExlAKCcTHFdLh7NEPUu5/DYWfP+F7L93YFKFXMcYra2hRJIKXNah18582h0/\nvWxW+70gs7ARFcVkCyAbWQ==\n-----END PRIVATE KEY-----\n",
          "client_email": "firebase-adminsdk-h7w09@get-fit-eat-well-70ea0.iam.gserviceaccount.com",
          "client_id": "110639202906223187741",
          "auth_uri": "https://accounts.google.com/o/oauth2/auth",
          "token_uri": "https://oauth2.googleapis.com/token",
          "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
          "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-h7w09%40get-fit-eat-well-70ea0.iam.gserviceaccount.com",
          "universe_domain": "googleapis.com"
        }),
        scopes);

    final accessSeverKey = client.credentials.accessToken.data;
    return accessSeverKey;
  }
}