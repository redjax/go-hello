package main

import (
	"fmt"

	"golang.org/x/text/cases"
	"golang.org/x/text/language"
)

func toTitleCase(s string) string {
	caser := cases.Title(language.English)
	return caser.String(s)
}

func toCapsCase(s string) string {
	caser := cases.Upper(language.English)
	return caser.String(s)
}

func SayHello(name string, enthusiastic bool) string {
	var message string

	if enthusiastic {
		capsCaseName := toCapsCase(name)
		message = fmt.Sprintf("HELLO, %s!!!", capsCaseName)
	} else {
		titleCasedName := toTitleCase(name)
		message = fmt.Sprintf("Hello, %s!", titleCasedName)
	}

	return message
}

func main() {
	message := SayHello("World", false)

	fmt.Println(message)
}
