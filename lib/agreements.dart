import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pwj/main.dart';
import 'package:url_launcher/url_launcher.dart';
import 'my_shared_preferences.dart';

Future<void> _launchUrl(String url) async {
  final Uri _url = Uri.parse(url);
  if (!await launchUrl(_url)) {
    throw Exception('Could not launch $_url');
  }
}

class Agreements extends StatelessWidget {
  const Agreements({super.key});

  Future<void> showDataUsageDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // User must tap a button to dismiss
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Proceed to Download?'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    child: Text('We\'re about to download necessary files for your app setup. This process could use a significant amount of data.')
                ),
                Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    child: Text('We recommend connecting to a Wi-Fi network before proceeding to avoid potential data charges.'),
                ),
                Container(
                    margin: EdgeInsets.symmetric(vertical: 10),
                    child: Text('Would you like to continue?')
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            TextButton(
              child: Text('Continue'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog and proceed with the download
                // Insert download function or data operation here
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoadingScreen()),
                );
              },
            ),
          ],
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    double marginHorizontal = 30;
    double containerWidth = MediaQuery.of(context).size.width;
    double buttonSize = (containerWidth - (3 * marginHorizontal)) / 2;
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Center(
                  child: Text(
                    "Hi!",
                    style: TextStyle(fontSize:40.0,
                        color: Color.fromRGBO(255, 255, 255, 0.87),
                        fontWeight: FontWeight.w600
                    ),
                    textAlign: TextAlign.center,
                  )
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 0, horizontal: 30),
                  child: Center(
                      child: Text(
                        "Before continuing, please agree to the terms of service and privacy policy.",
                        style: TextStyle(fontSize:25.0,
                          color: Color.fromRGBO(255, 255, 255, 0.60),
                        ),
                        textAlign: TextAlign.center,
                      )
                  )),
              Align(
                  alignment: Alignment.center,
                  child: ElevatedButton(
                      onPressed: () {_launchUrl("https://vocab-journey.pages.dev/termsconditions");},
                      style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                      child: Text(
                        'Terms and Conditions',
                        style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87)),
                      ))),
              Align(
                  alignment: Alignment.center,
                  child: ElevatedButton(
                      onPressed: () {_launchUrl("https://vocab-journey.pages.dev/privacypolicy");},
                      style: ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                      child: Text(
                        'Privacy Policy',
                        style: TextStyle(color: Color.fromRGBO(255, 255, 255, 0.87)),
                      ))),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 30),
                  child: Center(
                      child: Text(
                        "By clicking accept, you agree to the terms and conditions as well as the privacy policy mentioned above.",
                        style: TextStyle(fontSize:13.0,
                          color: Color.fromRGBO(255, 255, 255, 0.60),
                        ),
                        textAlign: TextAlign.center,
                      )
                  )),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      margin: EdgeInsets.fromLTRB(marginHorizontal, 0, 0, 0),
                      child: SizedBox(
                          width: buttonSize,
                          child: FilledButton(
                              style: const ButtonStyle(
                                backgroundColor: MaterialStatePropertyAll(Colors.blue),
                              ),
                              onPressed: () {
                                SystemNavigator.pop();
                              },
                              child: const Text(
                                "Reject",
                                style: TextStyle(fontSize:16.0,
                                  color: Color.fromRGBO(255, 255, 255, 0.87),
                                ),
                              )
                          )
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.fromLTRB(0, 0, marginHorizontal, 0),
                      child: SizedBox(
                          width: buttonSize,
                          child: FilledButton(
                              style: const ButtonStyle(
                                backgroundColor: MaterialStatePropertyAll(Colors.blue),
                              ),
                              onPressed: () {
                                showDataUsageDialog(context);
                              },
                              child: const Text(
                                "Accept",
                                style: TextStyle(fontSize:16.0,
                                  color: Color.fromRGBO(255, 255, 255, 0.87),
                                ),
                              )
                          )
                      ),
                    ),
              ])
            ]

        ),
      ),

    );
  }
}