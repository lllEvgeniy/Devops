// main.go
package main

import (
	"context"
	"time"

	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"k8s.io/apimachinery/pkg/apis/meta/v1/unstructured"
	"k8s.io/apimachinery/pkg/runtime/schema"
	"k8s.io/client-go/dynamic"
	"k8s.io/client-go/tools/clientcmd"
	"k8s.io/klog/v2"
)

func main() {
	klog.InitFlags(nil)

	// Используем стандартные правила загрузки kubeconfig
	loadingRules := clientcmd.NewDefaultClientConfigLoadingRules()
	configOverrides := &clientcmd.ConfigOverrides{}
	kubeConfig := clientcmd.NewNonInteractiveDeferredLoadingClientConfig(loadingRules, configOverrides)

	config, err := kubeConfig.ClientConfig()
	if err != nil {
		klog.Fatalf("Не удалось загрузить kubeconfig: %v", err)
	}

	// Создаём dynamic client для работы с CRD
	client, err := dynamic.NewForConfig(config)
	if err != nil {
		klog.Fatalf("Не удалось создать dynamic client: %v", err)
	}

	// GVR для нашего CRD
	gvr := schema.GroupVersionResource{
		Group:    "example.com",
		Version:  "v1",
		Resource: "databases",
	}

	// Получаем namespace по умолчанию
	namespace := "default"

	// Watch-цикл
	watcher, err := client.Resource(gvr).Namespace(namespace).Watch(context.TODO(), metav1.ListOptions{})
	if err != nil {
		klog.Fatalf("Не удалось запустить watch: %v", err)
	}

	klog.Info("Контроллер запущен. Ожидание новых Database...")

	for event := range watcher.ResultChan() {
		if event.Type == "ADDED" {
			obj := event.Object.(*unstructured.Unstructured)
			name := obj.GetName()
			ns := obj.GetNamespace()
			klog.Infof("Обнаружен новый Database: %s/%s", ns, name)

			// Запускаем обновление статуса через 10 секунд
			go func(dbName, dbNamespace string) {
				time.Sleep(10 * time.Second)
				klog.Infof("Обновляем статус Database %s/%s до 'Running'", dbNamespace, dbName)

				// Получаем текущий объект для получения resourceVersion
				currentObj, err := client.Resource(gvr).Namespace(dbNamespace).Get(
					context.TODO(),
					dbName,
					metav1.GetOptions{},
				)
				if err != nil {
					klog.Errorf("Ошибка получения объекта Database %s: %v", dbName, err)
					return
				}

				// Устанавливаем статус
				status := map[string]interface{}{
					"phase": "Running",
				}
				currentObj.Object["status"] = status

				// Обновляем объект
				_, err = client.Resource(gvr).Namespace(dbNamespace).UpdateStatus(
					context.TODO(),
					currentObj,
					metav1.UpdateOptions{},
				)
				if err != nil {
					klog.Errorf("Ошибка обновления статуса Database %s: %v", dbName, err)
				} else {
					klog.Infof("Статус Database %s/%s успешно обновлён до 'Running'", dbNamespace, dbName)
				}
			}(name, ns)
		}
	}
}
