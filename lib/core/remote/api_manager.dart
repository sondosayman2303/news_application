import 'package:dio/dio.dart';
import 'package:news_project/articles_response/articles_response.dart';
import 'package:news_project/model/source_response/sources_response.dart';
import '../resources/app_constants.dart';

class ApiManager{
  static Dio dio = Dio(
      BaseOptions(
          baseUrl: "https://newsapi.org"
      )
  );

  static Future<SourcesResponse?> getSources(String category)async{
    // &category=sports

    try{
      var response = await dio.get("/v2/top-headlines/sources",queryParameters: {
        "apiKey":apiKey,
        "category":category
      });
      var sourceResponse = SourcesResponse.fromJson(response.data);
      return sourceResponse;
    }catch(error){
      print(error);
    }
  }

  static Future<ArticlesResponse?> getArticles(String source)async{
    try{
      //?apiKey=d3e16e322c2e4c00b4b4f4967c290a7f
      var response = await dio.get(
          "/v2/everything",queryParameters: {
        "sources":source,
        "apiKey":apiKey
      });
      ArticlesResponse articlesResponse = ArticlesResponse.fromJson(response.data);
      return articlesResponse;
    }catch(e){
      print(e);
    }
  }

  static Future<ArticlesResponse?> searchArticles(String query) async {
    try {
      var response = await dio.get("/v2/everything", queryParameters: {
        "q": query,
        "apiKey": apiKey
      });
      ArticlesResponse articlesResponse = ArticlesResponse.fromJson(response.data);
      return articlesResponse;
    } catch (e) {
      print(e);
    }
  }

}