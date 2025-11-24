/**
* @File Name : WeatherServiceDynamicApex.cls
* @Description :'Integration LWC'
* @Author :'surya'
* @Last Modified By :
* @Last Modified On : November 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | November 24, 2025 |   | Initial Version
**/
public with sharing class WeatherServiceDynamic {

    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getWeatherByCity(String cityName) {
        
        // 1️⃣ Step — Get Latitude & Longitude
        Http http = new Http();
        HttpRequest geoReq = new HttpRequest();
        geoReq.setEndpoint('https://geocoding-api.open-meteo.com/v1/search?name=' + EncodingUtil.urlEncode(cityName, 'UTF-8'));
        geoReq.setMethod('GET');

        HttpResponse geoRes = http.send(geoReq);
        Map<String, Object> geoData = (Map<String, Object>) JSON.deserializeUntyped(geoRes.getBody());

        List<Object> results = (List<Object>) geoData.get('results');
        if (results == null || results.isEmpty()) {
            throw new AuraHandledException('City not found');
        }

        Map<String, Object> first = (Map<String, Object>) results[0];
        Decimal lat = (Decimal) first.get('latitude');
        Decimal lon = (Decimal) first.get('longitude');

        // 2️⃣ Step — Fetch Weather using lat + lon
        HttpRequest weatherReq = new HttpRequest();
        weatherReq.setEndpoint('https://api.open-meteo.com/v1/forecast?latitude=' 
                                + lat + '&longitude=' + lon + '&current_weather=true');
        weatherReq.setMethod('GET');

        HttpResponse weatherRes = http.send(weatherReq);
        Map<String, Object> weather = (Map<String, Object>) JSON.deserializeUntyped(weatherRes.getBody());

        return weather;
    }
}